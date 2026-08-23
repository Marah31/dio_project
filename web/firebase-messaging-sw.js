importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: 'AIzaSyCReoRONAUjNhDSSvE4dRPiLm5W0djO9xo',
    appId: '1:381096078568:web:2517a5bc3502bcdc68ed5d',
    messagingSenderId: '381096078568',
    projectId: 'flutter-project-13dcf',
    authDomain: 'flutter-project-13dcf.firebaseapp.com',
    storageBucket: 'flutter-project-13dcf.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/icons/Icon-192.png',
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});