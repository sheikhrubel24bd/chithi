# চিঠি
Firebase Authentication ও Cloud Firestore-ভিত্তিক রিয়েলটাইম ব্যক্তিগত চ্যাট।

## Firebase সেটআপ
1. Firebase Console-এ Project তৈরি করুন।
2. Authentication → Sign-in method → Email/Password চালু করুন।
3. Firestore Database তৈরি করুন।
4. Project settings → Your apps → Web app থেকে config কপি করে `public/firebase.js`-এ বসান।
5. Firestore Rules-এ `firestore.rules` প্রকাশ করুন।
6. Firebase Hosting-এ `public` ফোল্ডার deploy করুন।

## Hosting
```bash
npm install -g firebase-tools
firebase login
firebase init hosting
# public directory: public
firebase deploy
```
Spark free plan-এ সীমার মধ্যে ব্যবহার করুন। Blaze upgrade বা billing prompt এলে এখনই upgrade করবেন না।

ইউজারনেম Authentication-এর অভ্যন্তরীণ email alias হিসেবে ব্যবহৃত হয়; ব্যবহারকারীকে ইমেইল দিতে হয় না। `server.js` আর চ্যাটে ব্যবহৃত হয় না।
