/**
 * Firebase fonksiyonları için abonelik kontrolü yapılır.
 * Kullanıcıların Google Play Store abonelik durumu kontrol edilerek
 * Firestore veritabanına güncellenir.
 */

const functions = require("firebase-functions/v1");
const admin = require("firebase-admin");
const {google} = require("googleapis");

admin.initializeApp();
const db = admin.firestore();

const PACKAGE_NAME = "com.ciftcirehberi.app";
const SERVICE_ACCOUNT_KEY = require(
    "./ciftcirehberi-38fbecba8264.json",
); // Google Developer API JSON anahtar dosyanız
// Google Developer API JSON anahtar dosyanız

/**
 * Kullanıcıların aboneliklerini kontrol eder ve veritabanını günceller.
 */
async function checkSubscriptions() {
  try {
    const auth = new google.auth.GoogleAuth({
      credentials: SERVICE_ACCOUNT_KEY,
      scopes: [
        "https://www.googleapis.com/auth/androidpublisher",
      ],
    });

    const playDeveloperApi = google.androidpublisher({
      version: "v3",
      auth: await auth.getClient(),
    });

    const usersSnapshot = await db.collection("users").get();
    const updates = [];
    const now = Date.now();

    for (const doc of usersSnapshot.docs) {
      const userData = doc.data();
      const {purchaseToken, subscriptionId} = userData;

      if (!purchaseToken || !subscriptionId) {
        // Eksik bilgi varsa "abone" alanını false yap.
        updates.push(
            db.collection("users")
                .doc(doc.id)
                .set({abone: false}, {merge: true}),
        );
        continue;
      }

      try {
        const res = await playDeveloperApi.purchases.subscriptions.get({
          packageName: PACKAGE_NAME,
          subscriptionId,
          token: purchaseToken,
        });

        const subscriptionStatus = res.data;
        const expiryTimeMillis = parseInt(
            subscriptionStatus.expiryTimeMillis,
            10,
        );
        const autoRenewing = subscriptionStatus.autoRenewing || false;

        console.log(
            `Kullanıcı ${doc.id} - Expiry: ${
              new Date(expiryTimeMillis).toISOString()
            }`,
        );

        const updateData = {
          abone: expiryTimeMillis > now,
          renewalDate: autoRenewing ? expiryTimeMillis : null,
          endDate: expiryTimeMillis,
          Subscriptionstopped: expiryTimeMillis <= now,
        };

        updates.push(
            db.collection("users")
                .doc(doc.id)
                .set(updateData, {merge: true}),
        );
      } catch (error) {
        console.error(`Kullanıcı ${doc.id} için hata:`, error);

        updates.push(
            db.collection("users")
                .doc(doc.id)
                .set(
                    {abone: false},
                    {merge: true},
                ),
        );
      }
    }

    await Promise.all(updates);
    console.log("Abonelik kontrolü tamamlandı.");
  } catch (error) {
    console.error("Abonelik kontrolü sırasında hata:", error);
  }
}

/**
 * Her 3 dakikada bir çalıştırılan zamanlanmış görev.
 * Abonelik durumlarını kontrol eder.
 */
exports.scheduledSubscriptionCheck = functions.pubsub
    .schedule("every 24 hours")
    .onRun(async () => {
      console.log("Abonelik kontrolü başlatıldı...");
      await checkSubscriptions();
      return null;
    });
