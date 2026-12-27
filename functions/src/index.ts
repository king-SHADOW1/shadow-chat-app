import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

initializeApp();
const db = getFirestore();
const messaging = getMessaging();

/**
 * Sends a real FCM push to every other member of the chat when a new
 * message is created. The token field on the user doc is `fcmToken`.
 */
export const notifyNewMessage = onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;
    const chatId = event.params.chatId;
    const msg = snap.data() as Record<string, unknown>;
    const senderUid = String(msg.senderUid ?? "");
    if (!senderUid) return;

    const chatSnap = await db.doc(`chats/${chatId}`).get();
    if (!chatSnap.exists) return;
    const members = (chatSnap.data()?.members as string[] | undefined) ?? [];
    const recipients = members.filter((uid) => uid && uid !== senderUid);
    if (recipients.length === 0) return;

    const title = String(msg.senderName ?? "Shadow Chat");
    let body = String(msg.text ?? "").trim();
    if (!body) {
      const kind = String(msg.attachmentKind ?? "");
      if (kind === "photo") body = "صورة";
      else if (kind === "file") body = "ملف";
      else if (msg.voiceSeconds) body = "رسالة صوتية";
      else body = "رسالة جديدة";
    }
    if (body.length > 140) body = body.slice(0, 140);

    const tokens: string[] = [];
    await Promise.all(
      recipients.map(async (uid) => {
        const userSnap = await db.doc(`users/${uid}`).get();
        const token = userSnap.data()?.fcmToken as string | undefined;
        if (token) tokens.push(token);
      }),
    );
    if (tokens.length === 0) return;

    const resp = await messaging.sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: { chatId, senderUid },
      android: {
        priority: "high",
        notification: { channelId: "shadow_messages", sound: "default" },
      },
    });

    // Prune tokens FCM reports as gone so we never retry dead devices.
    const stale: string[] = [];
    resp.responses.forEach((r, i) => {
      const code = r.error?.code ?? "";
      if (
        code === "messaging/unregistered" ||
        code === "messaging/invalid-registration-token" ||
        code === "messaging/invalid-argument"
      ) {
        stale.push(tokens[i]);
      }
    });
    if (stale.length > 0) {
      await Promise.all(
        recipients.map(async (uid) => {
          const userSnap = await db.doc(`users/${uid}`).get();
          const token = userSnap.data()?.fcmToken as string | undefined;
          if (token && stale.includes(token)) {
            await db.doc(`users/${uid}`).set({ fcmToken: FieldValue.delete() }, { merge: true });
          }
        }),
      );
    }
  },
);
