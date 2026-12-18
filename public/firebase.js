// Firebase configuration for Chithi
import { initializeApp } from 'https://www.gstatic.com/firebasejs/11.6.0/firebase-app.js';
import { getAuth } from 'https://www.gstatic.com/firebasejs/11.6.0/firebase-auth.js';
import { getFirestore } from 'https://www.gstatic.com/firebasejs/11.6.0/firebase-firestore.js';

const firebaseConfig = {
  apiKey: 'AIzaSyBWCKswTG6sIGAxGvUFk5bkbiUVYHqAmHE',
  authDomain: 'chithi-70d0d.firebaseapp.com',
  projectId: 'chithi-70d0d',
  storageBucket: 'chithi-70d0d.firebasestorage.app',
  messagingSenderId: '447889356384',
  appId: '1:447889356384:web:2d49684f0e04060e54b505'
};

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const db = getFirestore(app);
