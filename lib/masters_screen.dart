// import 'package:flutter/material.dart';

// class MastersScreen extends StatelessWidget {
//   const MastersScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header Section with Add New button
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Masters',
//                           style: TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               'Manage all master data',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.grey,
//                               ),
//                             ),
//                             const Text(
//                               'for your laundry business',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.grey,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     ElevatedButton(
//                       onPressed: () {},
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       child: const Text('+ Add New'),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 32),

//                 // Master Cards
//                 _buildMasterCard(
//                   title: 'Categories',
//                   description: 'Add and manage laundry categories',
//                   itemCount: '12 categories',
//                 ),
//                 const SizedBox(height: 16),
//                 _buildMasterCard(
//                   title: 'Sub Categories',
//                   description: 'Add and manage laundry sub categories',
//                   itemCount: '24 sub categories',
//                 ),
//                 const SizedBox(height: 16),
//                 _buildMasterCard(
//                   title: 'Products & Pricing',
//                   description: 'Add products and manage their prices',
//                   itemCount: '36 products',
//                 ),
//                 const SizedBox(height: 16),
//                 _buildMasterCard(
//                   title: 'Delivery Areas',
//                   description: 'Manage service areas and delivery zones',
//                   itemCount: '8 items',
//                 ),
//                 const SizedBox(height: 16),
//                 _buildMasterCard(
//                   title: 'Time Slots',
//                   description: 'Manage available time slots for delivery',
//                   itemCount: '6 slots',
//                 ),
//                 const SizedBox(height: 16),
//                 _buildMasterCard(
//                   title: 'Packages',
//                   description: 'Manage laundry packages and deals',
//                   itemCount: '4 packages',
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildMasterCard({
//     required String title,
//     required String description,
//     required String itemCount,
//   }) {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               description,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey,
//               ),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   itemCount,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {},
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: const Text('Manage'),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class MastersScreen extends StatelessWidget {
  const MastersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Masters',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manage all master data',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'for your laundry business',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _buildMasterCard(
                  context,
                  title: 'Categories',
                  description: 'Add and manage laundry categories',
                  // itemCount: '12 categories',
                  route: '/categories',
                ),
                const SizedBox(height: 16),
                _buildMasterCard(
                  context,
                  title: 'Sub Categories',
                  description: 'Add and manage laundry sub categories',
                  // itemCount: '24 sub categories',
                  route: '/sub-categories',
                ),
                const SizedBox(height: 16),
                _buildMasterCard(
                  context,
                  title: 'Products & Pricing',
                  description: 'Add products and manage their prices',
                  // itemCount: '36 products',
                  route: '/products',
                ),
                const SizedBox(height: 16),
                _buildMasterCard(
                  context,
                  title: 'Product User Types',
                  description: 'Manage product pricing for different user types',
                  // itemCount: '48 items',
                  route: '/product-user-types',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMasterCard(
    BuildContext context, {
    required String title,
    required String description,
    // required String itemCount,
    required String route,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Text(
                //   itemCount,
                //   style: const TextStyle(
                //     fontSize: 14,
                //     color: Colors.black87,
                //   ),
                // ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, route);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Manage'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}