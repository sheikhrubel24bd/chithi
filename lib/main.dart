import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

const navy = Color(0xFF1F2A6B);
const orange = Color(0xFFE85A36);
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
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: navy, foregroundColor: Colors.white,
        elevation: 0, centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: navy, statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFFF4F5FB),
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
      SizedBox(width: 112, height: 112, child: SvgPicture.asset('assets/chithi_logo.svg')),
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
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Form(
        key: form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(width: 84, height: 84, child: SvgPicture.asset('assets/chithi_logo.svg')),
          const SizedBox(height: 8),
          const Text('চিঠি', textAlign: TextAlign.center, style: TextStyle(color: navy, fontSize: 42, fontWeight: FontWeight.bold)),
          Text(register ? 'নতুন অ্যাকাউন্ট খুলুন' : 'আপনার অ্যাকাউন্টে প্রবেশ করুন', textAlign: TextAlign.center),
          const SizedBox(height: 28),
          if (register) ...[
            TextFormField(controller: name, decoration: const InputDecoration(labelText: 'আপনার নাম'), validator: (v) => (v == null || v.trim().isEmpty) ? 'নাম লিখুন' : null),
            const SizedBox(height: 12),
          ],
          TextFormField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ইমেইল'), validator: (v) => (v == null || !v.contains('@')) ? 'সঠিক ইমেইল লিখুন' : null),
          const SizedBox(height: 12),
          TextFormField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'পাসওয়ার্ড'), validator: (v) => (v == null || v.length < 6) ? 'কমপক্ষে ৬ অক্ষর দিন' : null),
          if (register) ...[
            const SizedBox(height: 12),
            TextFormField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: 'পাসওয়ার্ড নিশ্চিত করুন'), validator: (v) => v != pass.text ? 'পাসওয়ার্ড মিলছে না' : null),
          ],
          if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error, style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 18),
          FilledButton(onPressed: busy ? null : submit, style: FilledButton.styleFrom(backgroundColor: navy, padding: const EdgeInsets.all(15)), child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(register ? 'অ্যাকাউন্ট খুলুন' : 'লগইন করুন')),
          TextButton(onPressed: busy ? null : () => setState(() { register = !register; error = ''; }), child: Text(register ? 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন' : 'নতুন অ্যাকাউন্ট খুলুন')),
        ]),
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
  int tab = 0;
  String search = '';
  String? peerId, peerName;
  final searchController = TextEditingController();
  User get me => FirebaseAuth.instance.currentUser!;
  String get myName => me.displayName ?? 'ব্যবহারকারী';
  String chatId(String a, String b) { final ids = [a,b]..sort(); return ids.join('__'); }
  @override
  void dispose() { searchController.dispose(); super.dispose(); }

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

  Widget _sidebar() => Container(color: navy, child: SafeArea(child: Container(color: Colors.white, child: Column(children: [
    Container(height: 76, color: navy, padding: const EdgeInsets.symmetric(horizontal: 18), child: Row(children: [
      SizedBox(width: 46, height: 46, child: SvgPicture.asset('assets/chithi_logo.svg')),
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
    ])),
    Padding(padding: const EdgeInsets.all(14), child: TextField(
      controller: searchController, onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'নাম দিয়ে খুঁজুন'),
    )),
    Expanded(child: IndexedStack(index: tab, children: [_chatsList(), _placeholder('গ্রুপ চ্যাট সুবিধা শিগগিরই আসছে'), _contactsList()])),
    NavigationBar(
      selectedIndex: tab, onDestinationSelected: (v) => setState(() { tab = v; search = ''; searchController.clear(); }),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'চ্যাট'),
        NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'গ্রুপ'),
        NavigationDestination(icon: Icon(Icons.contacts_outlined), label: 'কন্টাক্ট'),
      ],
    ),
  ]))));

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
        return ListTile(leading: _personAvatar(other, n), title: Text(n), subtitle: Text((data['lastMessage'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis), onTap: () => _open(other,n));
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
    SizedBox(width: 96, height: 96, child: SvgPicture.asset('assets/chithi_logo.svg')),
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
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
        title: Text(widget.peerName),
        actions: [
          IconButton(
            tooltip: 'অডিও কল (শিগগিরই আসছে)',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('অডিও কল সুবিধা শিগগিরই আসছে।')),
            ),
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            tooltip: 'ভিডিও কল (শিগগিরই আসছে)',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ভিডিও কল সুবিধা শিগগিরই আসছে।')),
            ),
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
                decoration: BoxDecoration(color: mine ? navy : const Color(0xFFEEF1FA), borderRadius: BorderRadius.circular(14)),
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
                  else
                    Text((m['text'] ?? '').toString(), style: TextStyle(color: mine ? Colors.white : navy, fontSize: 16)),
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
