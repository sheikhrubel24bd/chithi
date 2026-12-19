import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'dart:async';

const navy = Color(0xFF087DB8);
const orange = Color(0xFFE53946);
const knitCream = Color(0xFFFFE8C2);
const knitGreen = Color(0xFF19A83B);
const knitBlue = Color(0xFF0755A5);
const knitRed = Color(0xFFE53946);
const knitYellow = Color(0xFFFFC52E);
const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBWCKswTG6sIGAxGvUFk5bkbiUVYHqAmHE',
  authDomain: 'chithi-70d0d.firebaseapp.com',
  projectId: 'chithi-70d0d',
  storageBucket: 'chithi-70d0d.firebasestorage.app',
  messagingSenderId: '447889356384',
  appId: '1:447889356384:web:2d49684f0e04060e54b505',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const ChithiApp());
}

class ChithiApp extends StatelessWidget {
  const ChithiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'চিঠি',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy),
      scaffoldBackgroundColor: knitCream,
      appBarTheme: const AppBarTheme(
        backgroundColor: knitRed, foregroundColor: Colors.white,
        elevation: 0, centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: navy, statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFFFFF7E9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    ),
    home: const AuthGate(),
  );
}

class ChithiSplashScreen extends StatelessWidget {
  const ChithiSplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: navy,
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(width: 112, height: 112, child: Image.asset('assets/chithi_wool_logo.png', fit: BoxFit.contain)),
      SizedBox(height: 16),
      Text('চিঠি', style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      Text('আপনজনের সাথে সহজ ও নিরাপদ যোগাযোগ', style: TextStyle(color: Colors.white70, fontSize: 15)),
      SizedBox(height: 30),
      SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
    ])),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const ChithiSplashScreen();
      }
      return snap.data == null ? const LoginPage() : const HomePage();
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController();
  final pass = TextEditingController(), confirm = TextEditingController();
  bool register = false, busy = false;
  String error = '';
  @override
  void dispose() { name.dispose(); email.dispose(); pass.dispose(); confirm.dispose(); super.dispose(); }
  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() { busy = true; error = ''; });
    try {
      final auth = FirebaseAuth.instance;
      if (register) {
        final cred = await auth.createUserWithEmailAndPassword(email: email.text.trim().toLowerCase(), password: pass.text);
        await cred.user!.updateDisplayName(name.text.trim());
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'name': name.text.trim(), 'displayNameLower': name.text.trim().toLowerCase(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await auth.signInWithEmailAndPassword(email: email.text.trim().toLowerCase(), password: pass.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => error = switch (e.code) {
        'email-already-in-use' => 'এই ইমেইল দিয়ে আগে থেকেই অ্যাকাউন্ট আছে।',
        'invalid-credential' => 'ইমেইল অথবা পাসওয়ার্ড সঠিক নয়।',
        'weak-password' => 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের দিন।',
        'invalid-email' => 'সঠিক ইমেইল ঠিকানা দিন।',
        'too-many-requests' => 'অনেকবার চেষ্টা হয়েছে। পরে চেষ্টা করুন।',
        _ => e.message ?? 'লগইন করা যায়নি।',
      });
    } catch (e) { setState(() => error = 'সমস্যা হয়েছে: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: knitBlue,
    body: KnitBackdrop(base: knitBlue, child: SafeArea(
      child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: KnitPanel(
              color: knitBlue, radius: 34,
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                SizedBox(width: 116, height: 116,
                  child: Image.asset('assets/chithi_wool_logo.png', fit: BoxFit.contain)),
                const SizedBox(height: 8),
                const Text('চিঠি', style: TextStyle(color: Colors.white,
                  fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const Text('আপনজনের সাথে উষ্ণ যোগাযোগ',
                  style: TextStyle(color: Color(0xFFFFF0D5), fontSize: 14)),
              ]),
            )),
            const SizedBox(height: 22),
            KnitPanel(
              color: const Color(0xFFFFF1D9), radius: 28,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Form(key: form, child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(register ? 'নতুন চিঠির ঠিকানা খুলুন' : 'আবার স্বাগতম!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF087B32), fontSize: 23, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  Text(register ? 'আপনার তথ্য দিয়ে অ্যাকাউন্ট তৈরি করুন' : 'লগইন করে প্রিয়জনের সাথে কথা বলুন',
                    textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6D6659))),
                  const SizedBox(height: 22),
                  if (register) ...[
                    TextFormField(controller: name, textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'আপনার নাম', prefixIcon: Icon(Icons.person_outline, color: knitGreen)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'নাম লিখুন' : null),
                    const SizedBox(height: 13),
                  ],
                  TextFormField(controller: email, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'ইমেইল', prefixIcon: Icon(Icons.alternate_email, color: knitGreen)),
                    validator: (v) => (v == null || !v.contains('@')) ? 'সঠিক ইমেইল লিখুন' : null),
                  const SizedBox(height: 13),
                  TextFormField(controller: pass, obscureText: true,
                    decoration: const InputDecoration(labelText: 'পাসওয়ার্ড', prefixIcon: Icon(Icons.lock_outline, color: knitGreen)),
                    validator: (v) => (v == null || v.length < 6) ? 'কমপক্ষে ৬ অক্ষর দিন' : null),
                  if (register) ...[
                    const SizedBox(height: 13),
                    TextFormField(controller: confirm, obscureText: true,
                      decoration: const InputDecoration(labelText: 'পাসওয়ার্ড নিশ্চিত করুন', prefixIcon: Icon(Icons.verified_user_outlined, color: knitGreen)),
                      validator: (v) => v != pass.text ? 'পাসওয়ার্ড মিলছে না' : null),
                  ],
                  if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12),
                    child: Text(error, style: const TextStyle(color: knitRed), textAlign: TextAlign.center)),
                  const SizedBox(height: 20),
                  SizedBox(height: 54, child: FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(backgroundColor: knitGreen, foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19),
                        side: const BorderSide(color: Color(0xFFB5E0B8), width: 2)),
                      elevation: 3, shadowColor: const Color(0x663D2B18)),
                    child: busy ? const SizedBox(height: 22, width: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(register ? 'অ্যাকাউন্ট তৈরি করুন' : 'লগইন করুন',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)))),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: busy ? null : () => setState(() { register = !register; error = ''; }),
                    style: TextButton.styleFrom(foregroundColor: knitBlue),
                    child: Text(register ? 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন' : 'নতুন অ্যাকাউন্ট খুলুন',
                      style: const TextStyle(fontWeight: FontWeight.w700))),
                ],
              )),
            ),
            const SizedBox(height: 14),
            const Text('নরম উলের ছোঁয়ায়, আপনজনের কাছে',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF786C59), fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      )),
    )),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  StreamSubscription<QuerySnapshot<Map<String,dynamic>>>? _incomingCallsSub;
  final Set<String> _handledIncomingCalls = {};
  int tab = 0;
  String search = '';
  String? peerId, peerName;
  final searchController = TextEditingController();
  User get me => FirebaseAuth.instance.currentUser!;
  String get myName => me.displayName ?? 'ব্যবহারকারী';
  String chatId(String a, String b) { final ids = [a,b]..sort(); return ids.join('__'); }
  @override
  void initState() {
    super.initState();
    _incomingCallsSub = FirebaseFirestore.instance.collection('calls')
      .where('calleeUid', isEqualTo: me.uid)
      .where('status', isEqualTo: 'ringing')
      .snapshots().listen((snapshot) {
        for (final doc in snapshot.docs) {
          if (_handledIncomingCalls.contains(doc.id)) continue;
          _handledIncomingCalls.add(doc.id);
          final data = doc.data();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => IncomingCallPage(
                callId: doc.id,
                callerUid: data['callerUid'].toString(),
                callerName: (data['callerName'] ?? 'ব্যবহারকারী').toString(),
                callType: (data['callType'] ?? 'audio').toString(),
              ),
            ));
          });
        }
      });
  }

  @override
  void dispose() { _incomingCallsSub?.cancel(); searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final sidebar = _sidebar();
    final conversation = peerId == null ? _welcome() : _conversation();
    if (wide) return Scaffold(body: Row(children: [
      SizedBox(width: 380, child: sidebar),
      const VerticalDivider(width: 1),
      Expanded(child: conversation),
    ]));
    return Scaffold(body: peerId == null ? sidebar : conversation);
  }

  Widget _sidebar() => KnitBackdrop(base: knitCream, child: SafeArea(child: Column(children: [
    KnitPanel(color: knitBlue, radius: 0, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8), child: SizedBox(height: 60, child: Row(children: [
      SizedBox(width: 46, height: 46, child: Image.asset('assets/chithi_wool_logo.png', fit: BoxFit.contain)),
      const SizedBox(width: 10),
      const Text('চিঠি', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
      const Spacer(),
      PopupMenuButton<String>(iconColor: Colors.white, onSelected: (v) async {
        if (v == 'profile') _showProfileMenu();
        if (v == 'about') _message('চিঠি — আপনজনের সাথে সহজ যোগাযোগ।');
        if (v == 'logout') await FirebaseAuth.instance.signOut();
      }, itemBuilder: (_) => const [
        PopupMenuItem(value: 'profile', child: Text('প্রোফাইল')),
        PopupMenuItem(value: 'about', child: Text('অ্যাপ সম্পর্কে')),
        PopupMenuItem(value: 'logout', child: Text('লগআউট')),
      ]),
    ]))),
    Padding(padding: const EdgeInsets.all(14), child: TextField(
      controller: searchController, onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'নাম দিয়ে খুঁজুন'),
    )),
    Expanded(child: IndexedStack(index: tab, children: [_chatsList(), _placeholder('গ্রুপ চ্যাট সুবিধা শিগগিরই আসছে'), _contactsList()])),
    Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: knitCream, borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x553C2A16), blurRadius: 9, offset: Offset(0,4))]),
      child: NavigationBar(backgroundColor: Colors.transparent, elevation: 0, indicatorColor: knitGreen,
        selectedIndex: tab, onDestinationSelected: (v) => setState(() { tab = v; search = ''; searchController.clear(); }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble,color: Colors.white), label: 'চ্যাট'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups,color: Colors.white), label: 'গ্রুপ'),
          NavigationDestination(icon: Icon(Icons.contacts_outlined), selectedIcon: Icon(Icons.contacts,color: Colors.white), label: 'কন্টাক্ট'),
        ]),
    ),
  ])));

  Widget _placeholder(String text) => Center(child: Text(text, textAlign: TextAlign.center));
  Widget _chatsList() => StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: FirebaseFirestore.instance.collection('chats').where('members', arrayContains: me.uid).snapshots(),
    builder: (context, snap) {
      if (snap.hasError) return Center(child: Text('চ্যাট লোড হয়নি: ${snap.error}'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final docs = snap.data!.docs.where((d) {
        final members = List<String>.from(d.data()['members'] ?? []);
        final other = members.firstWhere((x) => x != me.uid, orElse: () => '');
        final n = (d.data()['names']?[other] ?? 'ব্যবহারকারী').toString().toLowerCase();
        return n.contains(search);
      }).toList()..sort((a,b) => ((b.data()['updatedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((a.data()['updatedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
      if (docs.isEmpty) return const Center(child: Text('এখনো কোনো চিঠি নেই। কাউকে খুঁজে শুরু করুন।'));
      return ListView(children: docs.map((d) {
        final data = d.data(); final members = List<String>.from(data['members'] ?? []);
        final other = members.firstWhere((x) => x != me.uid, orElse: () => '');
        final n = (data['names']?[other] ?? 'ব্যবহারকারী').toString();
        return Padding(padding: const EdgeInsets.symmetric(horizontal:12,vertical:5),
          child: KnitPanel(color: const Color(0xFFFFF8E9), radius: 22, padding: const EdgeInsets.symmetric(horizontal:12,vertical:5),
            child: ListTile(contentPadding: EdgeInsets.zero, leading: _personAvatar(other,n),
              title: Text(n,style: const TextStyle(fontWeight: FontWeight.w800,color: Color(0xFF173C2A))),
              subtitle: Text((data['lastMessage'] ?? '').toString(),maxLines:1,overflow:TextOverflow.ellipsis),
              onTap: () => _open(other,n))));
      }).toList());
    },
  );

  Widget _personAvatar(String uid, String name) => StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(
    stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
    builder: (context, snap) {
      final url = snap.data?.data()?['photoUrl']?.toString();
      if (url != null && url.isNotEmpty) {
        return CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFFE8EAF6),
          backgroundImage: NetworkImage(url),
          onBackgroundImageError: (_, __) {},
        );
      }
      final initial = name.isEmpty ? '?' : name.characters.first;
      return CircleAvatar(
        radius: 24,
        backgroundColor: navy,
        child: Text(initial, style: const TextStyle(color: Colors.white)),
      );
    },
  );

  Widget _contactsList() => StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: FirebaseFirestore.instance.collection('users').orderBy('displayNameLower').limit(100).snapshots(),
    builder: (context,snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final docs = snap.data!.docs.where((d) => d.id != me.uid && (d.data()['name'] ?? '').toString().toLowerCase().contains(search)).toList();
      if (docs.isEmpty) return const Center(child: Text('কোনো পরিচিতি পাওয়া যায়নি।'));
      return ListView(children: docs.map((d) {
        final n = (d.data()['name'] ?? 'ব্যবহারকারী').toString();
        return ListTile(leading: _personAvatar(d.id, n), title: Text(n), subtitle: const Text('চিঠি পাঠান'), onTap: () => _open(d.id,n));
      }).toList());
    },
  );

  Future<void> _open(String uid, String name) async {
    final id = chatId(me.uid,uid);
    final ref = FirebaseFirestore.instance.collection('chats').doc(id);
    final existing = await ref.get();
    if (!existing.exists) {
      await ref.set({'members':[me.uid,uid], 'names':{me.uid:myName,uid:name}, 'lastMessage':'', 'updatedAt':FieldValue.serverTimestamp()});
    }
    if (!mounted) return;
    setState(() { peerId=uid; peerName=name; });
  }

  Widget _welcome() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    SizedBox(width: 96, height: 96, child: Image.asset('assets/chithi_wool_logo.png', fit: BoxFit.contain)),
    SizedBox(height: 12), Text('চিঠিতে স্বাগতম', style: TextStyle(fontSize: 26, color: navy, fontWeight: FontWeight.bold)),
    Text('আপনজনের সাথে কথা বলা শুরু করুন।'),
  ]));

  Widget _conversation() => ChatView(
    peerId: peerId!, peerName: peerName ?? 'ব্যবহারকারী', myName: myName,
    chatId: chatId(me.uid,peerId!),
    onBack: () => setState(() { peerId=null; peerName=null; }),
  );

  void _showProfileMenu() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ChithiProfilePage(
        user: me,
        displayName: myName,
        onLogout: () async => FirebaseAuth.instance.signOut(),
      ),
    ));
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class ChithiProfilePage extends StatefulWidget {
  final User user;
  final String displayName;
  final Future<void> Function() onLogout;
  const ChithiProfilePage({
    super.key,
    required this.user,
    required this.displayName,
    required this.onLogout,
  });

  @override
  State<ChithiProfilePage> createState() => _ChithiProfilePageState();
}

class _ChithiProfilePageState extends State<ChithiProfilePage> {
  bool uploadingPhoto = false;
  String? photoUrl;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    photoUrl = widget.user.photoURL;
  }

  Future<void> _pickProfilePhoto() async {
    if (uploadingPhoto) return;
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 35,
    );
    if (file == null) return;
    setState(() => uploadingPhoto = true);
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > 500 * 1024) {
        throw Exception('ছবির সাইজ ৫০০ KB-এর বেশি। অন্য ছবি নির্বাচন করুন।');
      }
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/tmc3oz1q/image/upload'),
      )
        ..fields['upload_preset'] = 'chithi_images'
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception((result['error']?['message'] ?? 'প্রোফাইল ছবি আপলোড করা যায়নি').toString());
      }
      final url = result['secure_url'] as String?;
      if (url == null || url.isEmpty) throw Exception('ছবির URL পাওয়া যায়নি।');

      await widget.user.updatePhotoURL(url);
      await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({
        'photoUrl': url,
      }, SetOptions(merge: true));
      await widget.user.reload();
      if (!mounted) return;
      setState(() => photoUrl = FirebaseAuth.instance.currentUser?.photoURL ?? url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('প্রোফাইল ছবি আপডেট হয়েছে।')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('প্রোফাইল ছবি আপডেট হয়নি: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => uploadingPhoto = false);
    }
  }

  void _showPhoto() {
    final url = photoUrl;
    if (url == null || url.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _comingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title সুবিধা শিগগিরই আসছে।')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.displayName.isEmpty ? 'ব্যবহারকারী' : widget.displayName;
    final email = widget.user.email ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FC),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: navy,
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: _showPhoto,
                        child: CircleAvatar(
                          radius: 34,
                          backgroundColor: const Color(0xFF9BA7D5),
                          backgroundImage: photoUrl == null || photoUrl!.isEmpty ? null : NetworkImage(photoUrl!),
                          child: photoUrl == null || photoUrl!.isEmpty
                              ? Text(name.characters.first, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: _pickProfilePhoto,
                          borderRadius: BorderRadius.circular(20),
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: Colors.white,
                            child: uploadingPhoto
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.camera_alt, size: 16, color: navy),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(email, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'প্রোফাইল সম্পাদনা',
                    onPressed: () => _comingSoon(context, 'প্রোফাইল সম্পাদনা'),
                    icon: const Icon(Icons.edit, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                _ProfileMenuTile(icon: Icons.person_outline, title: 'আমার প্রোফাইল', onTap: () => _comingSoon(context, 'আমার প্রোফাইল')),
                _ProfileMenuTile(icon: Icons.groups_outlined, title: 'গ্রুপ তৈরি করুন', onTap: () => _comingSoon(context, 'গ্রুপ তৈরি')),
                _ProfileMenuTile(icon: Icons.bookmark_border, title: 'সংরক্ষিত বার্তা', onTap: () => _comingSoon(context, 'সংরক্ষিত বার্তা')),
                _ProfileMenuTile(icon: Icons.settings_outlined, title: 'সেটিংস', onTap: () => _comingSoon(context, 'সেটিংস')),
                _ProfileMenuTile(icon: Icons.help_outline, title: 'সহায়তা', onTap: () => _comingSoon(context, 'সহায়তা')),
                _ProfileMenuTile(icon: Icons.info_outline, title: 'অ্যাপ সম্পর্কে', onTap: () => _comingSoon(context, 'অ্যাপ সম্পর্কে')),
                const Divider(height: 24),
                _ProfileMenuTile(
                  icon: Icons.logout,
                  title: 'লগআউট',
                  color: orange,
                  onTap: () async {
                    await widget.onLogout();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = const Color(0xFF171923),
  });

  @override
  Widget build(BuildContext context) => ListTile(
    minVerticalPadding: 9,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    leading: Icon(icon, color: color, size: 26),
    title: Text(title, style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w500)),
    onTap: onTap,
  );
}

class ChatView extends StatefulWidget {
  final String peerId, peerName, myName, chatId;
  final VoidCallback onBack;
  const ChatView({super.key, required this.peerId, required this.peerName, required this.myName, required this.chatId, required this.onBack});
  @override
  State<ChatView> createState() => _ChatViewState();
}
class _ChatViewState extends State<ChatView> {
  final input = TextEditingController();
  bool sending = false;
  bool uploadingImage = false;
  final picker = ImagePicker();
  @override
  void dispose() { input.dispose(); super.dispose(); }

  Future<void> _startCall(String type) async {
    try {
      final me = FirebaseAuth.instance.currentUser!;
      final ref = FirebaseFirestore.instance.collection('calls').doc();
      await ref.set({
        'callerUid': me.uid,
        'callerName': widget.myName,
        'calleeUid': widget.peerId,
        'calleeName': widget.peerName,
        'callType': type,
        'status': 'ringing',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => CallPage(
          callId: ref.id,
          peerUid: widget.peerId,
          peerName: widget.peerName,
          callType: type,
          isCaller: true,
        ),
      ));
      // Save a call event in the same chat so both people can see call history.
      final finished = await ref.get();
      final callData = finished.data() ?? <String,dynamic>{};
      final status = (callData['status'] ?? 'missed').toString();
      final created = callData['createdAt'] as Timestamp?;
      final ended = callData['endedAt'] as Timestamp?;
      final duration = created != null && ended != null
          ? ended.toDate().difference(created.toDate()).inSeconds.clamp(0, 86400)
          : 0;
      final historyStatus = status == 'rejected' ? 'missed' : status;
      final label = type == 'video' ? 'ভিডিও কল' : 'অডিও কল';
      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId)
          .collection('messages').add({
        'senderUid': me.uid,
        'senderName': widget.myName,
        'type': 'call',
        'callId': ref.id,
        'callType': type,
        'callStatus': historyStatus,
        'durationSeconds': duration,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set({
        'lastMessage': historyStatus == 'missed' ? 'মিসড $label' : label,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('কল শুরু করা যায়নি: $e')),
      );
    }
  }

  Future<void> send() async {
    final text = input.text.trim(); if (text.isEmpty || sending) return;
    setState(() => sending = true);
    try {
      final db = FirebaseFirestore.instance;
      final chat = db.collection('chats').doc(widget.chatId);
      await chat.collection('messages').add({
        'senderUid': FirebaseAuth.instance.currentUser!.uid,
        'senderName': widget.myName, 'text': text, 'createdAt': FieldValue.serverTimestamp(),
      });
      await chat.set({'lastMessage':text, 'updatedAt':FieldValue.serverTimestamp()}, SetOptions(merge:true));
      input.clear();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('পাঠানো যায়নি: $e')));
    } finally { if (mounted) setState(() => sending = false); }
  }
  Future<void> pickAndSendImage() async {
    if (sending || uploadingImage) return;
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, maxHeight: 1200, imageQuality: 45);
    if (file == null) return;
    setState(() => uploadingImage = true);
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) {
        throw Exception('কমপ্রেস করার পরও ছবির সাইজ ২ MB-এর বেশি। ছোট ছবি নির্বাচন করুন।');
      }
      final name = file.name.toLowerCase();
      final allowed = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];
      if (!allowed.any(name.endsWith)) {
        throw Exception('শুধু JPG, PNG, WEBP বা GIF ছবি পাঠানো যাবে।');
      }
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/tmc3oz1q/image/upload'),
      )
        ..fields['upload_preset'] = 'chithi_images'
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception((result['error']?['message'] ?? 'ছবি আপলোড করা যায়নি').toString());
      }
      final imageUrl = result['secure_url'] as String?;
      if (imageUrl == null || imageUrl.isEmpty) throw Exception('ছবির URL পাওয়া যায়নি।');
      final db = FirebaseFirestore.instance;
      final chat = db.collection('chats').doc(widget.chatId);
      await chat.collection('messages').add({
        'senderUid': FirebaseAuth.instance.currentUser!.uid,
        'senderName': widget.myName,
        'type': 'image',
        'imageUrl': imageUrl,
        'fileName': file.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await chat.set({
        'lastMessage': 'ছবি',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ছবি পাঠানো যায়নি: $e')),
      );
    } finally {
      if (mounted) setState(() => uploadingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: knitCream,
      appBar: AppBar(
        backgroundColor: knitGreen,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
        title: Text(widget.peerName),
        actions: [
          IconButton(
            tooltip: 'অডিও কল (শিগগিরই আসছে)',
            onPressed: () => _startCall('audio'),
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            tooltip: 'ভিডিও কল (শিগগিরই আসছে)',
            onPressed: () => _startCall('video'),
            icon: const Icon(Icons.videocam_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(children: [
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
          stream: FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('createdAt').limit(500).snapshots(),
          builder: (context,snap) {
            if (snap.hasError) return Center(child: Text('মেসেজ লোড হয়নি: ${snap.error}'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snap.data!.docs;
            return ListView.builder(reverse: false, padding: const EdgeInsets.all(14), itemCount: docs.length, itemBuilder: (context,i) {
              final m = docs[i].data();
              final mine = m['senderUid'] == uid;
              final time = (m['createdAt'] as Timestamp?)?.toDate();
              return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(color: mine ? const Color(0xFFDDF3D5) : const Color(0xFFFFF8E9), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white,width:2), boxShadow: const [BoxShadow(color: Color(0x223D2B18),blurRadius:5,offset:Offset(0,2))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (m['type'] == 'image' && m['imageUrl'] != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: GestureDetector(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => Dialog(
                            backgroundColor: Colors.black,
                            insetPadding: const EdgeInsets.all(10),
                            child: Stack(children: [
                              Center(child: InteractiveViewer(
                                minScale: 0.8,
                                maxScale: 5,
                                child: Image.network(m['imageUrl'].toString(), fit: BoxFit.contain),
                              )),
                              Positioned(top: 2, right: 2, child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close, color: Colors.white),
                              )),
                            ]),
                          ),
                        ),
                        child: Image.network(
                          m['imageUrl'].toString(),
                          width: 220,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) => progress == null
                              ? child
                              : const SizedBox(width: 220, height: 150, child: Center(child: CircularProgressIndicator())),
                          errorBuilder: (context, error, stack) => const SizedBox(
                            width: 220, height: 90,
                            child: Center(child: Text('ছবি লোড হয়নি')),
                          ),
                        ),
                      ),
                    )
                  else if (m['type'] == 'call')
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        m['callStatus'] == 'missed' ? Icons.call_missed
                          : (m['callType'] == 'video' ? Icons.videocam : Icons.call),
                        color: m['callStatus'] == 'missed'
                          ? (mine ? Colors.orangeAccent : orange)
                          : (mine ? Colors.white : navy),
                      ),
                      const SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          '${m['callStatus'] == 'missed' ? 'মিসড ' : ''}${m['callType'] == 'video' ? 'ভিডিও কল' : 'অডিও কল'}',
                          style: TextStyle(color: mine ? Colors.white : navy, fontWeight: FontWeight.w600),
                        ),
                        if ((m['durationSeconds'] as num? ?? 0) > 0)
                          Text('সময়: ${((m['durationSeconds'] as num).toInt() ~/ 60).toString().padLeft(2,'0')}:${((m['durationSeconds'] as num).toInt() % 60).toString().padLeft(2,'0')}',
                            style: TextStyle(color: mine ? Colors.white70 : Colors.black54, fontSize: 12)),
                      ]),
                    ])
                  else
                    Text((m['text'] ?? '').toString(), style: const TextStyle(color: Color(0xFF173C2A), fontSize: 16)),
                  if (time != null) Text('${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}', style: TextStyle(color: mine ? Colors.white70 : Colors.black54, fontSize: 11)),
                ]),
              ));
            });
          },
        )),
        SafeArea(top:false, child: Padding(padding: const EdgeInsets.fromLTRB(8,8,8,8), child: Row(children: [
          IconButton(
            tooltip: 'ছবি পাঠান',
            onPressed: uploadingImage || sending ? null : pickAndSendImage,
            icon: uploadingImage
                ? const SizedBox(width:20, height:20, child:CircularProgressIndicator(strokeWidth:2))
                : const Icon(Icons.image_outlined, color: navy),
          ),
          Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'মেসেজ লিখুন', contentPadding: EdgeInsets.symmetric(horizontal:18, vertical:12)))),
          const SizedBox(width:6),
          IconButton.filled(onPressed: sending ? null : send, style: IconButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white), icon: sending ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Icon(Icons.send)),
        ]))),
      ]),
    );
  }
}


class IncomingCallPage extends StatelessWidget {
  final String callId, callerUid, callerName, callType;
  const IncomingCallPage({
    super.key, required this.callId, required this.callerUid,
    required this.callerName, required this.callType,
  });

  Future<void> _reject(BuildContext context) async {
    await FirebaseFirestore.instance.collection('calls').doc(callId).update({
      'status': 'rejected', 'endedAt': FieldValue.serverTimestamp(),
    });
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _answer(BuildContext context) async {
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => CallPage(
        callId: callId,
        peerUid: callerUid,
        peerName: callerName,
        callType: callType,
        isCaller: false,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: navy,
    body: SafeArea(child: Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(
          stream: FirebaseFirestore.instance.collection('users').doc(callerUid).snapshots(),
          builder: (context, snapshot) {
            final photo = snapshot.data?.data()?['photoUrl']?.toString();
            return CircleAvatar(
              radius: 58,
              backgroundColor: Colors.white24,
              backgroundImage: photo != null && photo.isNotEmpty ? NetworkImage(photo) : null,
              child: photo == null || photo.isEmpty
                  ? const Icon(Icons.person, size: 62, color: Colors.white)
                  : null,
            );
          },
        ),
        const SizedBox(height: 22),
        Text(callerName, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(callType == 'video' ? 'ভিডিও কল আসছে...' : 'অডিও কল আসছে...',
          style: const TextStyle(color: Colors.white70, fontSize: 17)),
        const SizedBox(height: 58),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _CallAction(icon: Icons.call_end, label: 'রিজেক্ট', color: orange,
            onTap: () => _reject(context)),
          const SizedBox(width: 54),
          _CallAction(icon: callType == 'video' ? Icons.videocam : Icons.call,
            label: 'রিসিভ', color: Colors.green,
            onTap: () => _answer(context)),
        ]),
      ],
    ))),
  );
}

class _CallAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _CallAction({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Column(children: [
    InkWell(onTap: onTap, borderRadius: BorderRadius.circular(40),
      child: CircleAvatar(radius: 31, backgroundColor: color,
        child: Icon(icon, color: Colors.white, size: 29))),
    const SizedBox(height: 9),
    Text(label, style: const TextStyle(color: Colors.white)),
  ]);
}

class CallPage extends StatefulWidget {
  final String callId, peerUid, peerName, callType;
  final bool isCaller;
  const CallPage({
    super.key, required this.callId, required this.peerUid,
    required this.peerName, required this.callType, required this.isCaller,
  });
  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peer;
  MediaStream? _localStream;
  StreamSubscription<DocumentSnapshot<Map<String,dynamic>>>? _callSub;
  StreamSubscription<QuerySnapshot<Map<String,dynamic>>>? _candidateSub;
  Timer? _durationTimer;
  bool _muted = false, _cameraOff = false, _speakerOn = true;
  bool _connected = false, _initializing = true, _ending = false, _allowPop = false;
  String? _error;
  int _seconds = 0;
  final Set<String> _seenCandidates = {};

  DocumentReference<Map<String,dynamic>> get _call =>
    FirebaseFirestore.instance.collection('calls').doc(widget.callId);

  @override
  void initState() {
    super.initState();
    _initializeCall();
  }

  Future<void> _initializeCall() async {
    try {
      await _localRenderer.initialize();
      await _remoteRenderer.initialize();
      final video = widget.callType == 'video';
      _localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': video ? {
          'facingMode': 'user',
          'width': {'ideal': 640},
          'height': {'ideal': 480},
          'frameRate': {'ideal': 20, 'max': 24},
        } : false,
      });
      _localRenderer.srcObject = _localStream;
      _peer = await createPeerConnection({
        'iceServers': [
          {'urls': 'stun:stun.l.google.com:19302'},
          {'urls': 'stun:stun1.l.google.com:19302'},
        ],
        'sdpSemantics': 'unified-plan',
      });
      for (final track in _localStream!.getTracks()) {
        await _peer!.addTrack(track, _localStream!);
      }
      _peer!.onTrack = (event) {
        if (event.streams.isNotEmpty && mounted) {
          setState(() {
            _remoteRenderer.srcObject = event.streams.first;
            _connected = true;
          });
          _startDuration();
        }
      };
      _peer!.onConnectionState = (state) {
        if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
          if (mounted) setState(() => _connected = true);
          _startDuration();
        } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
          if (mounted) setState(() => _error = 'নেটওয়ার্ক সংযোগ তৈরি হয়নি।');
        }
      };
      _peer!.onIceCandidate = (candidate) async {
        if (candidate.candidate == null) return;
        final collection = widget.isCaller ? 'callerCandidates' : 'calleeCandidates';
        await _call.collection(collection).add({
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      };

      if (widget.isCaller) {
        final offer = await _peer!.createOffer({
          'offerToReceiveAudio': true,
          'offerToReceiveVideo': video,
        });
        await _peer!.setLocalDescription(offer);
        await _call.update({'offer': {'sdp': offer.sdp, 'type': offer.type}});
        _callSub = _call.snapshots().listen((snapshot) async {
          final data = snapshot.data();
          if (data == null) return;
          if (data['status'] == 'rejected' || data['status'] == 'ended') {
            if (mounted && !_ending) _popCallScreen();
            return;
          }
          final answer = data['answer'];
          if (answer is Map && _peer != null && await _peer!.getRemoteDescription() == null) {
            await _peer!.setRemoteDescription(RTCSessionDescription(
              answer['sdp'] as String, answer['type'] as String));
            _listenForRemoteCandidates('calleeCandidates');
            if (mounted) setState(() => _connected = true);
          }
        });
      } else {
        final snapshot = await _call.get();
        final offer = snapshot.data()?['offer'];
        if (offer is! Map) throw Exception('কলের অফার পাওয়া যায়নি।');
        await _peer!.setRemoteDescription(RTCSessionDescription(
          offer['sdp'] as String, offer['type'] as String));
        _listenForRemoteCandidates('callerCandidates');
        final answer = await _peer!.createAnswer({
          'offerToReceiveAudio': true,
          'offerToReceiveVideo': video,
        });
        await _peer!.setLocalDescription(answer);
        await _call.update({
          'answer': {'sdp': answer.sdp, 'type': answer.type},
          'status': 'accepted',
        });
        _callSub = _call.snapshots().listen((snapshot) {
          final status = snapshot.data()?['status'];
          if ((status == 'ended' || status == 'rejected') && mounted && !_ending) {
            _popCallScreen();
          }
        });
      }
      if (mounted) setState(() => _initializing = false);
    } catch (e) {
      if (mounted) setState(() { _error = 'কল চালু করা যায়নি: $e'; _initializing = false; });
    }
  }

  void _listenForRemoteCandidates(String collection) {
    _candidateSub?.cancel();
    _candidateSub = _call.collection(collection).snapshots().listen((snapshot) async {
      for (final doc in snapshot.docs) {
        if (!_seenCandidates.add(doc.id)) continue;
        final data = doc.data();
        try {
          await _peer?.addCandidate(RTCIceCandidate(
            data['candidate'] as String?,
            data['sdpMid'] as String?,
            data['sdpMLineIndex'] as int?,
          ));
        } catch (_) {}
      }
    });
  }

  void _startDuration() {
    if (_durationTimer != null) return;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  String get _duration {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleSpeaker() async {
    _speakerOn = !_speakerOn;
    await Helper.setSpeakerphoneOn(_speakerOn);
    if (mounted) setState(() {});
  }

  Future<void> _toggleMic() async {
    _muted = !_muted;
    for (final track in _localStream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = !_muted;
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleCamera() async {
    _cameraOff = !_cameraOff;
    for (final track in _localStream?.getVideoTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = !_cameraOff;
    }
    if (mounted) setState(() {});
  }

  Future<void> _switchCamera() async {
    final tracks = _localStream?.getVideoTracks() ?? <MediaStreamTrack>[];
    if (tracks.isNotEmpty) await Helper.switchCamera(tracks.first);
  }

  void _popCallScreen() {
    if (!mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _endCall() async {
    if (_ending) return;
    _ending = true;
    try {
      await _call.update({'status': 'ended', 'endedAt': FieldValue.serverTimestamp()});
    } catch (_) {}
    await _cleanup();
    if (mounted) _popCallScreen();
  }

  Future<void> _cleanup() async {
    _durationTimer?.cancel();
    await _callSub?.cancel();
    await _candidateSub?.cancel();
    for (final track in _localStream?.getTracks() ?? <MediaStreamTrack>[]) {
      await track.stop();
    }
    await _localStream?.dispose();
    await _peer?.close();
    await _peer?.dispose();
    _localRenderer.srcObject = null;
    _remoteRenderer.srcObject = null;
    await _localRenderer.dispose();
    await _remoteRenderer.dispose();
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _callSub?.cancel();
    _candidateSub?.cancel();
    _localStream?.dispose();
    _peer?.close();
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.callType == 'video';
    return PopScope(
      canPop: _allowPop,
      child: Scaffold(
        backgroundColor: const Color(0xFF11152D),
        body: SafeArea(child: Stack(children: [
          if (video && _remoteRenderer.srcObject != null)
            Positioned.fill(child: RTCVideoView(_remoteRenderer,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))
          else
            Positioned.fill(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(
                stream: FirebaseFirestore.instance.collection('users').doc(widget.peerUid).snapshots(),
                builder: (context, snapshot) {
                  final photo = snapshot.data?.data()?['photoUrl']?.toString();
                  return CircleAvatar(
                    radius: 62,
                    backgroundColor: Colors.white12,
                    backgroundImage: photo != null && photo.isNotEmpty ? NetworkImage(photo) : null,
                    child: photo == null || photo.isEmpty
                        ? const Icon(Icons.person, color: Colors.white, size: 68)
                        : null,
                  );
                },
              ),
              const SizedBox(height: 22),
              Text(widget.peerName, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
              const SizedBox(height: 9),
              Text(_error ?? (_connected ? _duration : (_initializing ? 'কল সংযোগ হচ্ছে...' : 'অপর প্রান্তের অপেক্ষায়...')),
                style: const TextStyle(color: Colors.white70, fontSize: 16)),
            ])),
          if (video && _localRenderer.srcObject != null && !_cameraOff)
            Positioned(right: 16, top: 16, width: 112, height: 156,
              child: ClipRRect(borderRadius: BorderRadius.circular(14),
                child: RTCVideoView(_localRenderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))),
          if (video)
            Positioned(left: 18, top: 22, child: Text(
              _error ?? (_connected ? _duration : (_initializing ? 'সংযোগ হচ্ছে...' : 'কল চলছে')),
              style: const TextStyle(color: Colors.white, fontSize: 15))),
          Positioned(left: 0, right: 0, bottom: 24,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _CallAction(icon: _muted ? Icons.mic_off : Icons.mic,
                label: _muted ? 'মাইক চালু' : 'মিউট', color: Colors.white24, onTap: _toggleMic),
              if (!video) _CallAction(icon: _speakerOn ? Icons.volume_up : Icons.hearing,
                label: _speakerOn ? 'স্পিকার' : 'ইয়ারপিস', color: _speakerOn ? navy : Colors.white24,
                onTap: _toggleSpeaker),
              if (video) _CallAction(icon: _cameraOff ? Icons.videocam_off : Icons.videocam,
                label: 'ক্যামেরা', color: Colors.white24, onTap: _toggleCamera),
              if (video) _CallAction(icon: Icons.cameraswitch,
                label: 'ক্যামেরা বদল', color: Colors.white24, onTap: _switchCamera),
              _CallAction(icon: Icons.call_end, label: 'কল কাটুন',
                color: orange, onTap: _endCall),
            ]),
          ),
          if (_initializing)
            const Positioned(top: 18, right: 18,
              child: SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))),
        ])),
      ),
    );
  }
}

class KnitPanel extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry padding;
  const KnitPanel({super.key, required this.child, required this.color,
    this.radius = 20, this.padding = const EdgeInsets.all(8)});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color.lerp(color, Colors.white, .17)!, color, Color.lerp(color, Colors.black, .10)!]),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0xFF63D64D), width: 5),
      boxShadow: const [BoxShadow(color: Color(0x77301B10), blurRadius: 13, offset: Offset(0,6)),
        BoxShadow(color: Color(0x99FFFFFF), blurRadius: 2, offset: Offset(-2,-2))],
    ),
    child: CustomPaint(foregroundPainter: _StitchPainter(color), child: child),
  );
}
class _StitchPainter extends CustomPainter {
  final Color base;
  _StitchPainter(this.base);
  @override
  void paint(Canvas canvas, Size size) {
    final dark = Paint()..color = Color.lerp(base, Colors.black, .22)!.withValues(alpha:.42)
      ..strokeWidth = 3.3..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    final light = Paint()..color = Color.lerp(base, Colors.white, .60)!.withValues(alpha:.72)
      ..strokeWidth = 2.2..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    for (double y=9; y<size.height-4; y+=12) {
      for (double x=9+(((y/12).floor().isEven)?0:7); x<size.width-5; x+=14) {
        final path=Path()..moveTo(x-4,y-3)..cubicTo(x-5,y+1,x-2,y+5,x,y+5)
          ..cubicTo(x+2,y+5,x+5,y+1,x+4,y-3);
        canvas.drawPath(path, dark);
        canvas.drawPath(path.shift(const Offset(-1.1,-1.2)), light);
      }
    }
  }
  @override bool shouldRepaint(covariant _StitchPainter old) => old.base!=base;
}

class KnitBackdrop extends StatelessWidget {
  final Widget child; final Color base;
  const KnitBackdrop({super.key, required this.child, this.base = knitCream});
  @override Widget build(BuildContext context) => CustomPaint(
    painter: _KnitPainter(base), child: child);
}
class _KnitPainter extends CustomPainter {
  final Color base; _KnitPainter(this.base);
  @override void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..shader=LinearGradient(
      begin: Alignment.topLeft,end: Alignment.bottomRight,
      colors:[Color.lerp(base,Colors.white,.10)!,base,Color.lerp(base,Colors.black,.18)!]
    ).createShader(Offset.zero & size));
    final shadow=Paint()..color=Colors.black.withValues(alpha:.22)..strokeWidth=4
      ..strokeCap=StrokeCap.round..style=PaintingStyle.stroke;
    final shine=Paint()..color=Colors.white.withValues(alpha:.22)..strokeWidth=2.3
      ..strokeCap=StrokeCap.round..style=PaintingStyle.stroke;
    for(double y=-4;y<size.height+16;y+=15) {
      for(double x=-4;x<size.width+16;x+=15) {
        final cx=x+((y/15).floor().isEven?0:7.5);
        final path=Path()..moveTo(cx-5,y-5)..cubicTo(cx-7,y+1,cx-2,y+7,cx,y+7)
          ..cubicTo(cx+2,y+7,cx+7,y+1,cx+5,y-5);
        canvas.drawPath(path,shadow);
        canvas.drawPath(path.shift(const Offset(-1.3,-1.5)),shine);
      }
    }
  }
  @override bool shouldRepaint(covariant _KnitPainter old)=>old.base!=base;
}
