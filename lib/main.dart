import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Auth
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CodeSnap Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      // AuthGate bertugas mengecek status Login
      home: const AuthGate(),
    );
  }
}

// --- GATEKEEPER: CEK LOGIN/BELUM ---
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Jika User ada (sudah login), masuk ke HomePage
        if (snapshot.hasData) {
          return const HomePage();
        }
        // Jika tidak, masuk ke Login Page
        return const LoginPage();
      },
    );
  }
}

// --- LOGIN PAGE ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_2, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 20),
            const Text("Login CodeSnap", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(onPressed: _signIn, child: const Text("MASUK")),
                  ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
              child: const Text("Belum punya akun? Daftar disini"),
            )
          ],
        ),
      ),
    );
  }
}

// --- REGISTER PAGE ---
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) Navigator.pop(context); // Balik ke halaman login/authgate
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Akun Baru")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password (Min 6 Karakter)', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(onPressed: _register, child: const Text("DAFTAR SEKARANG")),
                  ),
          ],
        ),
      ),
    );
  }
}

// --- HOME PAGE (MODIFIKASI: Ada Tombol Logout) ---
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final List<Widget> _pages = [const GeneratePage(), const ScanPage(), const HistoryPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CodeSnap"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(), // Fungsi Logout
          )
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: 'Generate'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}

// --- GENERATE PAGE (MODIFIKASI: Simpan UserID) ---
class GeneratePage extends StatefulWidget {
  const GeneratePage({super.key});

  @override
  State<GeneratePage> createState() => _GeneratePageState();
}

class _GeneratePageState extends State<GeneratePage> {
  final TextEditingController _controller = TextEditingController();
  String _data = "";

  Future<void> _saveToFirebase(String value) async {
    if (value.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser; // Ambil User yg login
    if (user == null) return;

    await FirebaseFirestore.instance.collection('history').add({
      'data': value,
      'type': 'Generated',
      'userId': user.uid, // <--- PENTING: ID User disimpan
      'timestamp': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Disimpan ke akun Anda!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan sama seperti sebelumnya, dipersingkat utk hemat space
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _data.isNotEmpty ? QrImageView(data: _data, size: 200) : const SizedBox(height: 200, child: Center(child: Text("QR Area"))),
          const SizedBox(height: 20),
          TextField(controller: _controller, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Input Text')),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() => _data = _controller.text);
              FocusScope.of(context).unfocus();
              _saveToFirebase(_data);
            },
            child: const Text("Generate & Save"),
          )
        ],
      ),
    );
  }
}

// --- SCAN PAGE (MODIFIKASI: Simpan UserID) ---
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates, returnImage: false),
      onDetect: (capture) {
        if (!_isScanned) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            _isScanned = true;
            final String code = barcode.rawValue ?? "Unknown";
            final user = FirebaseAuth.instance.currentUser;

            if (user != null) {
              FirebaseFirestore.instance.collection('history').add({
                'data': code,
                'type': 'Scanned',
                'userId': user.uid, // <--- PENTING: ID User disimpan
                'timestamp': FieldValue.serverTimestamp(),
              });
            }

            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: const Text("Scan Result"),
                content: Text(code),
                actions: [TextButton(onPressed: () { Navigator.pop(context); _isScanned = false; }, child: const Text("OK"))],
              ),
            );
          }
        }
      },
    );
  }
}

// --- HISTORY PAGE (MODIFIKASI: Filter Query) ---
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      // FILTER: Hanya ambil data milik user yang sedang login
      stream: FirebaseFirestore.instance
          .collection('history')
          .where('userId', isEqualTo: user?.uid) // <--- FILTER PENTING
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Butuh Index Firestore. Cek Console Log!"));
        }
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final data = snapshot.data!.docs;
        if (data.isEmpty) return const Center(child: Text("Riwayat Kosong"));

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            var item = data[index];
            return ListTile(
              leading: Icon(item['type'] == 'Generated' ? Icons.qr_code : Icons.camera_alt),
              title: Text(item['data']),
              subtitle: Text(item['type']),
            );
          },
        );
      },
    );
  }
}