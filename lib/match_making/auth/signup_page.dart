// import 'package:flutter/material.dart';

// // void main() {
// //   runApp(const AurumApp());
// // }

// class AurumApp extends StatelessWidget {
//   const AurumApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Aurum - Create Account',
//       theme: ThemeData(
//         fontFamily: 'Plus Jakarta Sans',
//         scaffoldBackgroundColor: const Color(0xFFF9F8F6), // background-light
//         primaryColor: const Color(0xFFC0A062), // primary
//         textTheme: const TextTheme(
//           bodyMedium: TextStyle(color: Color(0xFF2C2A26)), // text-primary
//         ),
//       ),
//       darkTheme: ThemeData(
//         brightness: Brightness.dark,
//         fontFamily: 'Plus Jakarta Sans',
//         scaffoldBackgroundColor: const Color(0xFF1A1A1A), // background-dark
//         primaryColor: const Color(0xFFC0A062),
//         textTheme: const TextTheme(
//           bodyMedium: TextStyle(color: Color(0xFFF0F0F0)), // text-primary-dark
//         ),
//       ),
//       home: const CreateAccountPage(),
//     );
//   }
// }

// class CreateAccountPage extends StatefulWidget {
//   const CreateAccountPage({super.key});

//   @override
//   State<CreateAccountPage> createState() => _CreateAccountPageState();
// }

// class _CreateAccountPageState extends State<CreateAccountPage> {
//   bool showPassword = false;
//   bool showConfirmPassword = false;
//   bool termsAccepted = false;

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Scaffold(
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 400),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(
//                   'Aurum',
//                   style: TextStyle(
//                     fontFamily: 'Playfair Display',
//                     fontSize: 28,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 2,
//                     color: Theme.of(context).primaryColor,
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Container(
//                         height: 1,
//                         color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Icon(Icons.star, color: Theme.of(context).primaryColor, size: 20),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Container(
//                         height: 1,
//                         color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 40),
//                 Text(
//                   'Begin Your Story',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontFamily: 'Playfair Display',
//                     fontSize: 40,
//                     fontWeight: FontWeight.w500,
//                     color: isDark ? const Color(0xFFF0F0F0) : const Color(0xFF2C2A26),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 _buildTextField('FULL NAME', 'Enter your full name'),
//                 _buildTextField('EMAIL ADDRESS', 'Enter your email address', keyboardType: TextInputType.emailAddress),
//                 _buildPasswordField('PASSWORD', 'Create a secure password', showPassword, (val) {
//                   setState(() {
//                     showPassword = val;
//                   });
//                 }),
//                 _buildPasswordField('CONFIRM PASSWORD', 'Confirm your password', showConfirmPassword, (val) {
//                   setState(() {
//                     showConfirmPassword = val;
//                   });
//                 }),
//                 Row(
//                   children: [
//                     Checkbox(
//                       value: termsAccepted,
//                       onChanged: (val) {
//                         setState(() {
//                           termsAccepted = val ?? false;
//                         });
//                       },
//                       activeColor: Theme.of(context).primaryColor,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
//                     ),
//                     Expanded(
//                       child: RichText(
//                         text: TextSpan(
//                           text: 'I agree to the ',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
//                           ),
//                           children: [
//                             TextSpan(
//                               text: 'Terms & Conditions',
//                               style: TextStyle(
//                                 decoration: TextDecoration.underline,
//                                 color: Theme.of(context).primaryColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: () {},
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Theme.of(context).primaryColor,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(28),
//                         side: BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
//                       ),
//                       textStyle: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     child: Text(
//                       'Create Account',
//                       style: TextStyle(
//                         color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9F8F6),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Text.rich(
//                   TextSpan(
//                     text: 'Already a member? ',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
//                     ),
//                     children: [
//                       TextSpan(
//                         text: 'Sign In',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           color: Theme.of(context).primaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(String label, String placeholder, {TextInputType keyboardType = TextInputType.text}) {
//     final isDark = WidgetsBinding.instance.window.platformBrightness == Brightness.dark;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 1,
//             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
//           ),
//         ),
//         const SizedBox(height: 6),
//         TextField(
//           keyboardType: keyboardType,
//           decoration: InputDecoration(
//             hintText: placeholder,
//             filled: true,
//             fillColor: Colors.transparent,
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: const Color(0xFFC0A062)),
//             ),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordField(String label, String placeholder, bool show, Function(bool) onToggle) {
//     final isDark = WidgetsBinding.instance.window.platformBrightness == Brightness.dark;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 1,
//             color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
//           ),
//         ),
//         const SizedBox(height: 6),
//         Stack(
//           children: [
//             TextField(
//               obscureText: !show,
//               decoration: InputDecoration(
//                 hintText: placeholder,
//                 filled: true,
//                 fillColor: Colors.transparent,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(color: isDark ? const Color(0xFF444444) : const Color(0xFFD6D0C4)),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(color: const Color(0xFFC0A062)),
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//               ),
//             ),
//             Positioned(
//               right: 0,
//               top: 0,
//               bottom: 0,
//               child: IconButton(
//                 icon: const Icon(Icons.visibility, size: 24),
//                 color: isDark ? const Color(0xFF999999) : const Color(0xFF6E6B66),
//                 onPressed: () {
//                   onToggle(!show);
//                 },
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }


// lib/match_making/create_account_page.dart
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/emojione_monotone.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  bool showPassword = false;
  bool showConfirmPassword = false;
  bool termsAccepted = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Aurum',
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: isDark
                            ? const Color(0xFF444444)
                            : const Color(0xFFD6D0C4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Iconify(
                      EmojioneMonotone.tulip,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: isDark
                            ? const Color(0xFF444444)
                            : const Color(0xFFD6D0C4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Text(
                  'Begin Your Story',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: 40,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? const Color(0xFFF0F0F0)
                        : const Color(0xFF2C2A26),
                  ),
                ),
                const SizedBox(height: 40),

                _buildTextField('FULL NAME', 'Enter your full name'),
                _buildTextField(
                  'EMAIL ADDRESS',
                  'Enter your email address',
                  keyboardType: TextInputType.emailAddress,
                ),
                _buildPasswordField(
                  'PASSWORD',
                  'Create a secure password',
                  showPassword,
                  (val) {
                    setState(() {
                      showPassword = val;
                    });
                  },
                ),
                _buildPasswordField(
                  'CONFIRM PASSWORD',
                  'Confirm your password',
                  showConfirmPassword,
                  (val) {
                    setState(() {
                      showConfirmPassword = val;
                    });
                  },
                ),

                Row(
                  children: [
                    Checkbox(
                      value: termsAccepted,
                      onChanged: (val) {
                        setState(() {
                          termsAccepted = val ?? false;
                        });
                      },
                      activeColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to the ',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? const Color(0xFF999999)
                                : const Color(0xFF6E6B66),
                          ),
                          children: [
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: In production - validate form, create account with Firebase Auth, save user data
                      /*
                      PRODUCTION IMPLEMENTATION:
                      1. Validate all form fields
                      2. Create user account with Firebase Auth
                      3. Save basic user data to Firestore
                      4. Send email verification
                      5. Navigate to profile creation
                      */
                      Navigator.pushReplacementNamed(context, '/profile-creation');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: BorderSide(
                          color: Theme.of(context).primaryColor,
                          width: 1.5,
                        ),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(
                      'Create Account',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF1A1A1A)
                            : const Color(0xFFF9F8F6),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  child: Text.rich(
                    TextSpan(
                      text: 'Already a member? ',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? const Color(0xFF999999)
                            : const Color(0xFF6E6B66),
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign In',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String placeholder, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isDark =
        WidgetsBinding.instance.window.platformBrightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
            color: isDark
                ? const Color(0xFF999999)
                : const Color(0xFF6E6B66),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: placeholder,
            filled: true,
            fillColor: Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark
                    ? const Color(0xFF444444)
                    : const Color(0xFFD6D0C4),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark
                    ? const Color(0xFF444444)
                    : const Color(0xFFD6D0C4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFC0A062)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(
    String label,
    String placeholder,
    bool show,
    Function(bool) onToggle,
  ) {
    final isDark =
        WidgetsBinding.instance.window.platformBrightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
            color: isDark
                ? const Color(0xFF999999)
                : const Color(0xFF6E6B66),
          ),
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            TextField(
              obscureText: !show,
              decoration: InputDecoration(
                hintText: placeholder,
                filled: true,
                fillColor: Colors.transparent,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF444444)
                        : const Color(0xFFD6D0C4),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF444444)
                        : const Color(0xFFD6D0C4),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFFC0A062)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: IconButton(
                icon: const Icon(Icons.visibility, size: 24),
                color: isDark
                    ? const Color(0xFF999999)
                    : const Color(0xFF6E6B66),
                onPressed: () {
                  onToggle(!show);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

