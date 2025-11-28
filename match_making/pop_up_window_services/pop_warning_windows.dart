
// void _showLuxuryRestrictedDialog() {
//   showGeneralDialog(
//     context: context,
//     barrierDismissible: true,
//     barrierLabel: '',
//     transitionDuration: const Duration(milliseconds: 300),
//     pageBuilder: (_, __, ___) {
//       return Center(
//         child: Container(
//           margin: const EdgeInsets.symmetric(horizontal: 24),
//           padding: const EdgeInsets.all(28),
//           constraints: const BoxConstraints(maxWidth: 360),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(28),
//             border: Border.all(
//               color: Colors.amber.shade200.withOpacity(.4),
//               width: 1.2,
//             ),
//             color: Colors.black.withOpacity(0.65),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.45),
//                 blurRadius: 20,
//                 offset: const Offset(0, 12),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.auto_awesome,
//                   color: Colors.amber.shade300, size: 42),

//               const SizedBox(height: 18),

//               Text(
//                 "Exclusive Feature",
//                 style: TextStyle(
//                   fontFamily: "Cormorant Garamond",
//                   fontSize: 26,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.amber.shade200,
//                 ),
//                 textAlign: TextAlign.center,
//               ),

//               const SizedBox(height: 12),

//               Text(
//                 "This premium service is not available under your current plan.",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 16,
//                   height: 1.4,
//                   color: Colors.amber.shade100.withOpacity(0.85),
//                   fontFamily: "Cormorant Garamond",
//                 ),
//               ),

//               const SizedBox(height: 26),

//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor:
//                       Colors.amber.shade300.withOpacity(.9),
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(
//                       vertical: 14, horizontal: 28),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                 ),
//                 onPressed: () => Navigator.pop(context),
//                 child: Text(
//                   "Understood",
//                   style: TextStyle(
//                     fontFamily: "Cormorant Garamond",
//                     fontSize: 18,
//                     color: Colors.brown.shade900,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//     transitionBuilder: (_, anim, __, child) {
//       return FadeTransition(
//         opacity: CurvedAnimation(
//           parent: anim,
//           curve: Curves.easeOutCubic,
//         ),
//         child: ScaleTransition(
//           scale: Tween(begin: 0.85, end: 1.0).animate(
//             CurvedAnimation(
//               parent: anim,
//               curve: Curves.easeOutExpo,
//             ),
//           ),
//           child: child,
//         ),
//       );
//     },
//   );
// }

