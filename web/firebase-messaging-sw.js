importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts(
  "https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js"
);

firebase.initializeApp({
  apiKey: "AIzaSyA7UM5oIVWrVhiC7qcWzXEPhO-maG9zRgc",
  authDomain: "nanobananacomic-482111.firebaseapp.com",
  projectId: "nanobananacomic-482111",
  storageBucket: "nanobananacomic-482111.firebasestorage.app",
  messagingSenderId: "825058605387",
  appId: "1:825058605387:web:4054733402424d65be50ce",
  measurementId: "G-QKDCD1ZGW5",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log(
    "[firebase-messaging-sw.js] Received background message ",
    payload
  );
  // Customize notification here
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png",
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
