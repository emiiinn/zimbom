const { onObjectFinalized } = require("firebase-functions/v2/storage");
const admin = require("firebase-admin");

admin.initializeApp();

// --- 1. OAuth 2.0 Bilgileri ---
const CLIENT_ID = GOOGLE_CLIENT_ID;
const CLIENT_SECRET = GOOGLE_CLIENT_SECRET;
const REFRESH_TOKEN = GOOGLE_REFRESH_TOKEN;

const TARGET_FOLDER_NAME = "Zimbom Storage Sync";

// Hedef klasörü bulan veya oluşturan yardımcı fonksiyon
async function getOrCreateTargetFolder(drive) {
  const response = await drive.files.list({
    q: `mimeType='application/vnd.google-apps.folder' and name='${TARGET_FOLDER_NAME}' and trashed=false`,
    fields: "files(id, name)",
    spaces: "drive",
  });

  if (response.data.files && response.data.files.length > 0) {
    return response.data.files[0].id;
  }

  const newFolder = await drive.files.create({
    requestBody: {
      name: TARGET_FOLDER_NAME,
      mimeType: "application/vnd.google-apps.folder",
    },
    fields: "id",
  });

  console.log(`Hedef klasör oluşturuldu (ID: ${newFolder.data.id})`);
  return newFolder.data.id;
}

// --- 2. Storage Tetikleyicisi ---
exports.syncPhotoToDrive = onObjectFinalized(
  { region: "europe-west3", cpu: 1, memory: "512MiB" },
  async (event) => {
    const object = event.data;
    const filePath = object.name;
    const contentType = object.contentType;

    // Resim dışındakileri hemen filtrele
    if (!contentType || !contentType.startsWith("image/")) {
      return null;
    }

    // Ağır kütüphaneler sadece tetiklenme anında yüklenir (Timeout'u önler)
    const { google } = require("googleapis");
    const { Storage } = require("@google-cloud/storage");

    const oauth2Client = new google.auth.OAuth2(
      CLIENT_ID,
      CLIENT_SECRET,
      "https://developers.google.com/oauthplayground"
    );

    oauth2Client.setCredentials({ refresh_token: REFRESH_TOKEN });

    const drive = google.drive({ version: "v3", auth: oauth2Client });
    const gcs = new Storage();
    const bucket = gcs.bucket(object.bucket);
    const file = bucket.file(filePath);

    try {
      const folderId = await getOrCreateTargetFolder(drive);
      const readStream = file.createReadStream();
      const fileName = filePath.split("/").pop();

      const response = await drive.files.create({
        requestBody: {
          name: fileName,
          parents: [folderId],
        },
        media: {
          mimeType: contentType,
          body: readStream,
        },
        fields: "id, name",
      });

      console.log(`Fotoğraf Drive'a aktarıldı: ${response.data.name} (ID: ${response.data.id})`);
      return response.data;
    } catch (error) {
      console.error("Drive yükleme hatası:", error);
      throw error;
    }
  }
);