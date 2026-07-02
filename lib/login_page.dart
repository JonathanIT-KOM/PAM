import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'register_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Fungsi Login Utama
  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username dan Password wajib diisi cuy'),
          backgroundColor: Colors.redAccent, 
          behavior: SnackBarBehavior.floating,
        ),
      );
      return; 
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: username,
        password: password,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Gagal: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // FUNGSI LANGSUNG KIRIM EMAIL FORGOT PASSWORD VIA FIREBASE
  Future<void> _sendForgotPassword() async {
    final email = _usernameController.text.trim();

    // Validasi apakah kolom Email (username) sudah diisi atau belum
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi dulu kolom Email di atas untuk reset password!'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      // Perintah Firebase untuk mengirim link reset password ke email tujuan
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Link reset password udah dikirim ke email cuy'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim email: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff030712),
                  Color.fromARGB(255, 10, 26, 61),
                  Color(0xff050a18),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Positioned.fill(
            child: CustomPaint(
              painter: BackgroundLinesPainter(),
            ),
          ),

          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 380,
              height: 380,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x350052FF), 
                    Color(0x000052FF),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: Container(
              width: 320,
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x2500D4FF), 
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
                    Padding(
                      padding: const EdgeInsets.only(top: 55),
                      child: CustomPaint(
                        painter: HexagonCardPainter(),
                        child: Container(
                          width: 410,
                          padding: const EdgeInsets.only(left: 18, right: 18, top: 65, bottom: 45),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Sign In",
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
                                  painter: ArrowInputPainter(),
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
                                  painter: ArrowInputPainter(),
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
                                  onTap: _login,
                                  child: CustomPaint(
                                    painter: ButtonPainter(),
                                    child: const SizedBox(
                                      width: 230,
                                      height: 52,
                                      child: Center(
                                        child: Text(
                                          "Login",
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

                              SizedBox(
                                width: 310,
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 20,
                                  runSpacing: 12,
                                  children: [
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _rememberMe = !_rememberMe;
                                          });
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: Checkbox(
                                                value: _rememberMe,
                                                activeColor: const Color(0xff00D4FF),
                                                side: const BorderSide(color: Colors.white70, width: 1.5),
                                                onChanged: (val) {
                                                  setState(() {
                                                    _rememberMe = val ?? false;
                                                  });
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Text(
                                              "Remember me",
                                              style: TextStyle(
                                                color: Color.fromARGB(251, 255, 255, 255),
                                                fontSize: 12.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    
                                    // TOMBOL FORGOT PASSWORD LANGSUNG ACTION
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: _sendForgotPassword, // Eksekusi fungsi kirim email langsung
                                        child: const Text(
                                          "Forgot Password?",
                                          style: TextStyle(
                                            color: Color.fromARGB(255, 255, 255, 255),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 25),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Belum punya akun? ", style: TextStyle(color: Color.fromARGB(153, 255, 255, 255), fontSize: 13)),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const RegisterPage()),
                                        );
                                      },
                                      child: const Text(
                                        "SIGN UP",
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
                    Positioned(
                      top: 0,
                      child: CustomPaint(
                        painter: SmallHexagonPainter(),
                        child: const SizedBox(
                          width: 105,
                          height: 105,
                          child: Center(
                            child: Icon(
                              Icons.person_rounded,
                              size: 55,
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

// Custom Painter tetap dipertahankan di bawah (tidak ada perubahan pada desain background)
class BackgroundLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5;
    double w = size.width; double h = size.height;
    paint.color = const Color(0xff0052FF).withOpacity(0.15);
    Path path1 = Path()..moveTo(0, h * 0.2)..cubicTo(w * 0.3, h * 0.1, w * 0.6, h * 0.5, w, h * 0.4);
    canvas.drawPath(path1, paint);
    paint.color = const Color(0xff00D4FF).withOpacity(0.12);
    Path path2 = Path()..moveTo(w, h * 0.7)..cubicTo(w * 0.7, h * 0.8, w * 0.4, h * 0.4, 0, h * 0.6);
    canvas.drawPath(path2, paint);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HexagonCardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..shader = const LinearGradient(colors: [Color(0xff0052FF), Color(0xff00A3FF), Color(0xff00D4FF)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    Path path = Path(); double w = size.width; double h = size.height; double r = 42.0;
    path.moveTo(w * 0.5, 0); path.lineTo(w - r, h * 0.18); path.quadraticBezierTo(w, h * 0.21, w, h * 0.24); path.lineTo(w, h * 0.76); path.quadraticBezierTo(w, h * 0.79, w - r, h * 0.82); path.lineTo(w * 0.5 + r, h); path.quadraticBezierTo(w * 0.5, h, w * 0.5, h); path.lineTo(w * 0.5 - r, h); path.quadraticBezierTo(w * 0.5, h, w * 0.5 - r, h); path.lineTo(r, h * 0.82); path.quadraticBezierTo(0, h * 0.79, 0, h * 0.76); path.lineTo(0, h * 0.24); path.quadraticBezierTo(0, h * 0.21, r, h * 0.18); path.close();
    canvas.drawPath(path, paint);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ArrowInputPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = Colors.white.withOpacity(0.95)..style = PaintingStyle.fill;
    Path path = Path(); double w = size.width; double h = size.height;
    path.moveTo(22, 0); path.lineTo(w - 22, 0); path.lineTo(w, h * 0.5); path.lineTo(w - 22, h); path.lineTo(22, h); path.lineTo(0, h * 0.5); path.close();
    canvas.drawPath(path, paint);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ButtonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = const Color(0xff0A1128)..style = PaintingStyle.fill;
    Path path = Path(); double w = size.width; double h = size.height;
    path.moveTo(18, 0); path.lineTo(w - 18, 0); path.lineTo(w, h * 0.5); path.lineTo(w - 18, h); path.lineTo(18, h); path.lineTo(0, h * 0.5); path.close();
    canvas.drawPath(path, paint);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SmallHexagonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint bgPaint = Paint()..color = const Color(0xff0052FF)..style = PaintingStyle.fill;
    Paint borderPaint = Paint()..color = const Color(0xff00D4FF)..style = PaintingStyle.stroke..strokeWidth = 3.5;
    Path path = Path(); double w = size.width; double h = size.height;
    path.moveTo(w * 0.5, 0); path.lineTo(w, h * 0.25); path.lineTo(w, h * 0.75); path.lineTo(w * 0.5, h); path.lineTo(0, h * 0.75); path.lineTo(0, h * 0.25); path.close();
    canvas.drawPath(path, bgPaint); canvas.drawPath(path, borderPaint);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}