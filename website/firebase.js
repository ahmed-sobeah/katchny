import config from "./config.js";
import { initializeApp } from "https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js";
import * as A from "https://www.gstatic.com/firebasejs/11.10.0/firebase-auth.js";
import * as F from "https://www.gstatic.com/firebasejs/11.10.0/firebase-firestore.js";
const app = initializeApp(config),
  auth = A.getAuth(app),
  db = F.getFirestore(app);
let stops = [];
export function watch(change, update, error) {
  A.onAuthStateChanged(auth, async (u) => {
    stops.splice(0).forEach((stop) => stop());
    change(u);
    if (!u?.emailVerified) return;
    try {
      const profile = F.doc(db, "profiles", u.uid);
      await F.runTransaction(db, async (tx) => {
        if (!(await tx.get(profile)).exists)
          tx.set(profile, {
            id: u.uid,
            email: u.email,
            role: "client",
            first_name: u.displayName || "",
            last_name: "",
          });
      });
    } catch (e) {
      error(e);
    }
    if (auth.currentUser !== u) return;
    function listen(key, path, ...filters) {
      stops.push(
        F.onSnapshot(
          F.query(F.collection(db, path), ...filters),
          (snap) =>
            update(
              key,
              snap.docs.map((d) => ({ ...d.data(), id: d.id })),
            ),
          error,
        ),
      );
    }
    listen("sports", "sports");
    listen("coaches", "coaches", F.where("approved", "==", true));
    listen("sessions", "slots", F.where("client_id", "==", u.uid));
    listen("open", "slots", F.where("client_id", "==", ""));
    listen(
      "messages",
      "profiles/" + u.uid + "/messages",
      F.orderBy("created_at"),
      F.limitToLast(40),
    );
  });
}
export async function account(mode, email, password) {
  if (mode === "logout") return A.signOut(auth);
  if (mode === "reset") return A.sendPasswordResetEmail(auth, email);
  if (mode === "google")
    return A.signInWithPopup(auth, new A.GoogleAuthProvider());
  if (mode === "login")
    return A.signInWithEmailAndPassword(auth, email, password);
  if (mode === "signup")
    await A.createUserWithEmailAndPassword(auth, email, password);
  return A.sendEmailVerification(auth.currentUser);
}
export function book(id) {
  return F.updateDoc(F.doc(db, "slots", id), {
    client_id: auth.currentUser.uid,
  });
}
export function send(text) {
  const ref = F.doc(
    F.collection(db, "profiles", auth.currentUser.uid, "messages"),
  );
  return F.setDoc(ref, {
    id: ref.id,
    text,
    role: "user",
    created_at: F.serverTimestamp(),
  });
}
