import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

void _register() async {
  final username = _usernameController.text.trim();
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  // 1. Validasi Input Kosong
  if (username.isEmpty || email.isEmpty || password.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua kolom wajib diisi!'),
        backgroundColor: Colors.redAccent,
      ),
    );
    return;
  }

  // 2. Tampilkan Loading Dialog agar user tahu proses sedang berjalan
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(child: CircularProgressIndicator()),
  );

  try {
    print("Mencoba mendaftarkan email: $email ke Firebase...");

    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    print("Firebase Auth Berhasil! UID: ${userCredential.user?.uid}");

    // Simpan username ke display name Firebase
    await userCredential.user?.updateDisplayName(username);

    // Tutup Loading Dialog
    if (!mounted) return;
    Navigator.pop(context);

    // Tampilkan SnackBar Sukses yang SEBENARNYA
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Registrasi Berhasil! Akun sudah masuk Firebase.'),
        backgroundColor: Colors.green,
      ),
    );

    // Kembali ke halaman Login
    Navigator.pop(context);

  } on FirebaseAuthException catch (e) {
    if (!mounted) return;
    Navigator.pop(context); // Tutup Loading
    
    print("Gagal di Firebase Auth: [${e.code}] - ${e.message}");
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal: ${e.message}'),
        backgroundColor: Colors.red,
      ),
    );
  } catch (e) {
    if (!mounted) return;
    Navigator.pop(context); // Tutup Loading
    
    print("Error Umum Terjadi: $e");
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Terjadi kesalahan sistem: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // =========================================================
          // 1. GRADASI DASAR BACKGROUND (SENADA DENGAN LOGIN)
          // =========================================================
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff030712),
                  Color(0xff081125),
                  Color(0xff050a18),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Positioned.fill(
            child: CustomPaint(
              painter: RegisterBackgroundLinesPainter(),
            ),
          ),

          Positioned(
            top: -20,
            right: -40,
            child: Container(
              width: 280,
              height: 280,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x300052FF),
                    Color(0x000052FF),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Container(
              width: 320,
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x2000D4FF),
                    Color(0x0000D4FF),
                  ],
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),

          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // KARTU HEXAGON UTAMA (DISEPAKATI LEBAR 410)
                    Padding(
                      padding: const EdgeInsets.only(top: 55),
                      child: CustomPaint(
                        painter: RegisterHexagonCardPainter(),
                        child: Container(
                          width: 410,
                          padding: const EdgeInsets.only(left: 18, right: 18, top: 65, bottom: 45),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Sign Up",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  shadows: [
                                    Shadow(
                                      color: Color(0x8000D4FF),
                                      blurRadius: 12,
                                    )
                                  ]
                                ),
                              ),
                              const SizedBox(height: 35),

                              SizedBox(
                                width: 310,
                                child: CustomPaint(
                                  painter: RegisterArrowInputPainter(),
                                  child: SizedBox(
                                    height: 55,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 42),
                                        const Icon(Icons.person_outline, color: Color(0xff00D4FF), size: 24),
                                        const SizedBox(width: 10),
                                        Container(width: 1, height: 22, color: Colors.grey.shade300),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextField(
                                            controller: _usernameController,
                                            style: const TextStyle(color: Colors.black87),
                                            decoration: const InputDecoration(
                                              hintText: "Username",
                                              hintStyle: TextStyle(color: Colors.grey),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(vertical: 2),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 25),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),

                              SizedBox(
                                width: 310,
                                child: CustomPaint(
                                  painter: RegisterArrowInputPainter(),
                                  child: SizedBox(
                                    height: 55,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 42),
                                        const Icon(Icons.email_outlined, color: Color(0xff00D4FF), size: 24),
                                        const SizedBox(width: 10),
                                        Container(width: 1, height: 22, color: Colors.grey.shade300),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextField(
                                            controller: _emailController,
                                            keyboardType: TextInputType.emailAddress,
                                            style: const TextStyle(color: Colors.black87),
                                            decoration: const InputDecoration(
                                              hintText: "Email",
                                              hintStyle: TextStyle(color: Colors.grey),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(vertical: 2),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 25),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),

                              SizedBox(
                                width: 310,
                                child: CustomPaint(
                                  painter: RegisterArrowInputPainter(),
                                  child: SizedBox(
                                    height: 55,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 42),
                                        const Icon(Icons.lock_open_outlined, color: Color(0xff00D4FF), size: 24),
                                        const SizedBox(width: 10),
                                        Container(width: 1, height: 22, color: Colors.grey.shade300),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextField(
                                            controller: _passwordController,
                                            obscureText: _obscurePassword,
                                            style: const TextStyle(color: Colors.black87),
                                            decoration: const InputDecoration(
                                              hintText: "Password",
                                              hintStyle: TextStyle(color: Colors.grey),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(vertical: 2),
                                            ),
                                          ),
                                        ),
                                        MouseRegion(
                                          cursor: SystemMouseCursors.click,
                                          child: IconButton(
                                            icon: Icon(
                                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                              color: Colors.black54,
                                              size: 22,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword = !_obscurePassword;
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 25),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 35),

                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: _register,
                                  child: CustomPaint(
                                    painter: RegisterButtonPainter(),
                                    child: const SizedBox(
                                      width: 230,
                                      height: 52,
                                      child: Center(
                                        child: Text(
                                          "Register",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Sudah punya akun? ", style: TextStyle(color: Colors.white60, fontSize: 13)),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context); // Kembali ke LoginPage
                                      },
                                      child: const Text(
                                        "SIGN IN",
                                        style: TextStyle(
                                          color: Color.fromARGB(255, 255, 255, 255), 
                                          fontWeight: FontWeight.bold, 
                                          fontSize: 13,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // AVATAR KEPALA HEXAGON KECIL (DENGAN IKON ADD USER)
                    Positioned(
                      top: 0,
                      child: CustomPaint(
                        painter: RegisterSmallHexagonPainter(),
                        child: const SizedBox(
                          width: 105,
                          height: 105,
                          child: Center(
                            child: Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterBackgroundLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    double w = size.width;
    double h = size.height;

    // Garis abstrak versi register (sedikit diubah polanya agar dinamis)
    paint.color = const Color(0xff00D4FF).withOpacity(0.14);
    Path path1 = Path();
    path1.moveTo(0, h * 0.8);
    path1.cubicTo(w * 0.4, h * 0.9, w * 0.5, h * 0.3, w, h * 0.5);
    canvas.drawPath(path1, paint);

    paint.color = const Color(0xff0052FF).withOpacity(0.12);
    Path path2 = Path();
    path2.moveTo(w, h * 0.2);
    path2.cubicTo(w * 0.6, h * 0.4, w * 0.3, h * 0.1, 0, h * 0.35);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RegisterHexagonCardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xff0052FF), 
          Color(0xff00A3FF), 
          Color(0xff00D4FF), 
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    Path path = Path();
    double w = size.width;
    double h = size.height;
    double r = 42.0; 

    path.moveTo(w * 0.5, 0);
    path.lineTo(w - r, h * 0.18);
    path.quadraticBezierTo(w, h * 0.21, w, h * 0.24);
    path.lineTo(w, h * 0.76);
    path.quadraticBezierTo(w, h * 0.79, w - r, h * 0.82);
    path.lineTo(w * 0.5 + r, h);
    path.quadraticBezierTo(w * 0.5, h, w * 0.5, h);
    path.lineTo(w * 0.5 - r, h);
    path.quadraticBezierTo(w * 0.5, h, w * 0.5 - r, h);
    path.lineTo(r, h * 0.82);
    path.quadraticBezierTo(0, h * 0.79, 0, h * 0.76);
    path.lineTo(0, h * 0.24);
    path.quadraticBezierTo(0, h * 0.21, r, h * 0.18);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RegisterArrowInputPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.white.withOpacity(0.95)
      ..style = PaintingStyle.fill;

    Path path = Path();
    double w = size.width;
    double h = size.height;

    path.moveTo(22, 0);
    path.lineTo(w - 22, 0);
    path.lineTo(w, h * 0.5);
    path.lineTo(w - 22, h);
    path.lineTo(22, h);
    path.lineTo(0, h * 0.5);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RegisterButtonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xff0A1128) 
      ..style = PaintingStyle.fill;

    Path path = Path();
    double w = size.width;
    double h = size.height;

    path.moveTo(18, 0);
    path.lineTo(w - 18, 0);
    path.lineTo(w, h * 0.5);
    path.lineTo(w - 18, h);
    path.lineTo(18, h);
    path.lineTo(0, h * 0.5);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RegisterSmallHexagonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint bgPaint = Paint()
      ..color = const Color(0xff0052FF) 
      ..style = PaintingStyle.fill;

    Paint borderPaint = Paint()
      ..color = const Color(0xff00D4FF) 
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    Path path = Path();
    double w = size.width;
    double h = size.height;

    path.moveTo(w * 0.5, 0);
    path.lineTo(w, h * 0.25);
    path.lineTo(w, h * 0.75);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.75);
    path.lineTo(0, h * 0.25);
    path.close();

    canvas.drawPath(path, bgPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}