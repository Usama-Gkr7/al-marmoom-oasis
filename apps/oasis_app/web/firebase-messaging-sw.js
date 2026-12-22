// Shows push notifications while the web app is closed or in the background.
// A service worker cannot read the app's build settings, so it carries the web app's public Firebase
// identifiers itself (they are not secrets). Keep the SDK version in step with firebase_core_web.
// shortcut: one Firebase project for every build, move these values into the build when a second
// project (staging) exists.
importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.4.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyC6CC_zZ0CadMeV1LSKOb-c-eNHP0i-pHo',
  authDomain: 'al-marmoom-oasis.firebaseapp.com',
  projectId: 'al-marmoom-oasis',
  storageBucket: 'al-marmoom-oasis.firebasestorage.app',
  messagingSenderId: '410001286870',
  appId: '1:410001286870:web:0580467a4bdb496fde0b77',
});

// Firebase shows the notification itself (title, body, icon and link come from send-push).
firebase.messaging();
