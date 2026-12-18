import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
        return ListTile(leading: CircleAvatar(backgroundColor: navy, child: Text(n.isEmpty ? '?' : n[0], style: const TextStyle(color: Colors.white))), title: Text(n), subtitle: Text((data['lastMessage'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis), onTap: () => _open(other,n));
      }).toList());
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
        return ListTile(leading: CircleAvatar(backgroundColor: navy, child: Text(n.isEmpty ? '?' : n[0], style: const TextStyle(color: Colors.white))), title: Text(n), subtitle: const Text('চিঠি পাঠান'), onTap: () => _open(d.id,n));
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42, height: 4,
                decoration: BoxDecoration(color: const Color(0xFFD9DCEB), borderRadius: BorderRadius.circular(8)),
              ),
              const SizedBox(height: 24),
              CircleAvatar(
                radius: 38,
                backgroundColor: const Color(0xFFEEF1FA),
                child: Text(
                  myName.isEmpty ? '?' : myName.characters.first,
                  style: const TextStyle(color: navy, fontSize: 30, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),
              Text(myName, style: const TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(me.email ?? '', style: const TextStyle(color: Colors.black54, fontSize: 14)),
              const SizedBox(height: 22),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline, color: navy),
                title: const Text('প্রোফাইল তথ্য'),
                subtitle: const Text('আপনার অ্যাকাউন্টের নাম ও ইমেইল'),
                onTap: () => Navigator.pop(sheetContext),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline, color: navy),
                title: const Text('চিঠি সম্পর্কে'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _message('চিঠি — আপনজনের সাথে সহজ ও নিরাপদ যোগাযোগ।');
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout, color: orange),
                title: const Text('লগআউট', style: TextStyle(color: orange, fontWeight: FontWeight.w600)),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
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
                  Text((m['text'] ?? '').toString(), style: TextStyle(color: mine ? Colors.white : navy, fontSize: 16)),
                  if (time != null) Text('${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}', style: TextStyle(color: mine ? Colors.white70 : Colors.black54, fontSize: 11)),
                ]),
              ));
            });
          },
        )),
        SafeArea(top:false, child: Padding(padding: const EdgeInsets.fromLTRB(10,8,10,8), child: Row(children: [
          Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'মেসেজ লিখুন', contentPadding: EdgeInsets.symmetric(horizontal:18, vertical:12)))),
          const SizedBox(width:8),
          IconButton.filled(onPressed: sending ? null : send, style: IconButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white), icon: sending ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Icon(Icons.send)),
        ]))),
      ]),
    );
  }
}
