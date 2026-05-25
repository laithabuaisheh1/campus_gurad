// import 'package:flutter/material.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _obscurePassword = true;
//   bool _isLoading = false;

//   void _handleLogin() async {
//     if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please fill all fields'),
//           backgroundColor: Color(0xFFCC0000),
//         ),
//       );
//       return;
//     }
//     setState(() => _isLoading = true);
//     await Future.delayed(const Duration(seconds: 1));
//     if (mounted) {
//       setState(() => _isLoading = false);
//       Navigator.pushReplacementNamed(context, '/home');
//     }
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFCC0000),
//       body: Column(
//         children: [
//           // Red top section
//           const Expanded(flex: 2, child: SizedBox()),

//           // White card
//           Expanded(
//             flex: 5,
//             child: Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(32),
//                   topRight: Radius.circular(32),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Title
//                   Center(
//                     child: Text(
//                       'Login',
//                       style: TextStyle(
//                         fontSize: 30,
//                         fontWeight: FontWeight.bold,
//                         color: const Color(0xFFCC0000),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 32),

//                   // Email field
//                   _buildTextField(
//                     controller: _emailController,
//                     hint: 'E-mail',
//                     icon: Icons.email_outlined,
//                     keyboardType: TextInputType.emailAddress,
//                   ),
//                   const SizedBox(height: 16),

//                   // Password field
//                   _buildTextField(
//                     controller: _passwordController,
//                     hint: 'Password',
//                     icon: Icons.lock_outline,
//                     obscure: _obscurePassword,
//                     suffix: IconButton(
//                       icon: Icon(
//                         _obscurePassword

//                         color: Colors.grey,
//                       ),
//                       onPressed: () =>
//                           setState(() => _obscurePassword = !_obscurePassword),
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // Forgot password
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {},
//                       child: const Text(
//                         'Forgot Password?',
//                         style: TextStyle(color: Colors.black54, fontSize: 13),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Login button
//                   SizedBox(
//                     width: double.infinity,
//                     height: 52,
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _handleLogin,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.black,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: _isLoading
//                           ? const SizedBox(
//                               width: 22,
//                               height: 22,
//                               child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5,
//                               ),
//                             )
//                           : const Text(
//                               'Login',
//                               style: TextStyle(
//                                 fontSize: 17,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     bool obscure = false,
//     TextInputType? keyboardType,
//     Widget? suffix,
//   }) {
//     return TextField(
//       controller: controller,
//       obscureText: obscure,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(color: Colors.black45),
//         prefixIcon: Icon(icon, color: const Color(0xFFCC0000)),
//         suffixIcon: suffix,
//         enabledBorder: const UnderlineInputBorder(
//           borderSide: BorderSide(color: Colors.black26),
//         ),
//         focusedBorder: const UnderlineInputBorder(
//           borderSide: BorderSide(color: Color(0xFFCC0000), width: 2),
//         ),
//       ),
//     );
//   }
// }
