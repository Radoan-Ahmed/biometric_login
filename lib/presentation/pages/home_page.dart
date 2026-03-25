import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  final String authMethod;

  const HomePage({super.key, required this.authMethod});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // bKash header
          Container(
            padding: const EdgeInsets.only(top: 50, bottom: 24, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE2136E), Color(0xFF8B0050)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'b',
                              style: TextStyle(
                                color: Color(0xFFE2136E),
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'bKash',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined,
                          color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Greeting
                const Text(
                  'Welcome back! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Signed in via ${authMethod == 'pin' ? 'PIN' : 'Fingerprint'}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),

                // Balance card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Balance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '৳ 12,540',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(width: 4),
                          Padding(
                            padding: EdgeInsets.only(bottom: 4),
                            child: Text(
                              '.00',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Quick actions grid
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildQuickActions(),
                  const SizedBox(height: 24),
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildTransactions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.send_rounded, 'label': 'Send Money', 'color': 0xFFE2136E},
      {'icon': Icons.add_circle_outline, 'label': 'Add Money', 'color': 0xFF2196F3},
      {'icon': Icons.shopping_bag_outlined, 'label': 'Payment', 'color': 0xFF4CAF50},
      {'icon': Icons.account_balance_outlined, 'label': 'Bank', 'color': 0xFFFF9800},
      {'icon': Icons.phone_android, 'label': 'Mobile Top-Up', 'color': 0xFF9C27B0},
      {'icon': Icons.receipt_long_outlined, 'label': 'Bills', 'color': 0xFF00BCD4},
      {'icon': Icons.savings_outlined, 'label': 'Savings', 'color': 0xFF795548},
      {'icon': Icons.more_horiz, 'label': 'More', 'color': 0xFF607D8B},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) {
        final action = actions[i];
        return Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Color(action['color'] as int).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                action['icon'] as IconData,
                color: Color(action['color'] as int),
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              action['label'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Color(0xFF555555)),
              maxLines: 2,
            ),
          ],
        );
      },
    );
  }

  Widget _buildTransactions() {
    final txns = [
      {
        'name': 'Rahim Ahmed',
        'type': 'Send Money',
        'amount': '-৳ 500',
        'time': '2 hrs ago',
        'icon': Icons.arrow_upward,
        'color': 0xFFE53935,
      },
      {
        'name': 'Grameenphone',
        'type': 'Mobile Top-Up',
        'amount': '-৳ 100',
        'time': 'Yesterday',
        'icon': Icons.phone_android,
        'color': 0xFFE53935,
      },
      {
        'name': 'Salary Credit',
        'type': 'Bank Transfer',
        'amount': '+৳ 15,000',
        'time': '3 days ago',
        'icon': Icons.arrow_downward,
        'color': 0xFF43A047,
      },
    ];

    return Column(
      children: txns.map((t) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color(t['color'] as int).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  t['icon'] as IconData,
                  color: Color(t['color'] as int),
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['name'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t['type'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    t['amount'] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(t['color'] as int),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t['time'] as String,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
