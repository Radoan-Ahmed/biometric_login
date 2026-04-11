import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/api_client.dart';
import '../bloc/auth_cubit.dart';

class HomePage extends StatefulWidget {
  final String accessToken;
  final String displayName;

  const HomePage({
    super.key,
    required this.accessToken,
    required this.displayName,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _balance = '...';
  bool _loadingBalance = true;
  final _apiClient = ApiClient();

  @override
  void initState() {
    super.initState();
    _fetchBalance();
  }

  Future<void> _fetchBalance() async {
    try {
      // This call auto-attaches the JWT from SecureStorage via the interceptor
      final response = await _apiClient.dio.get('/api/balance');
      if (mounted) {
        setState(() {
          _balance = '৳ ${(response.data['balance'] as num).toStringAsFixed(2)}';
          _loadingBalance = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _balance = '—'; _loadingBalance = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header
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
                    Row(children: [
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text('b', style: TextStyle(
                            color: Color(0xFFE2136E), fontSize: 22,
                            fontWeight: FontWeight.bold, fontStyle: FontStyle.italic,
                          )),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('bKash', style: TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,
                      )),
                    ]),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(children: [
                          const Icon(Icons.lock, color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Text('Biometric', style: TextStyle(
                            color: Colors.white.withOpacity(0.9), fontSize: 11,
                          )),
                        ]),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white, size: 22),
                        onPressed: () => context.read<AuthCubit>().logout(),
                      ),
                    ]),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Welcome, ${widget.displayName} 👋',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Signed in via fingerprint',
                  style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13)),
                const SizedBox(height: 20),

                // Balance card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Available Balance',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                    const SizedBox(height: 6),
                    _loadingBalance
                        ? const SizedBox(
                            width: 100, height: 36,
                            child: LinearProgressIndicator(
                              backgroundColor: Colors.white24,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(_balance, style: const TextStyle(
                            color: Colors.white, fontSize: 30,
                            fontWeight: FontWeight.bold, letterSpacing: 1,
                          )),
                  ]),
                ),
              ],
            ),
          ),

          // Quick actions
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quick Actions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                  const SizedBox(height: 16),
                  _buildGrid(),
                  const SizedBox(height: 24),
                  const Text('Recent Transactions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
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

  Widget _buildGrid() {
    final actions = [
      {'icon': Icons.send_rounded,          'label': 'Send Money',    'color': 0xFFE2136E},
      {'icon': Icons.add_circle_outline,    'label': 'Add Money',     'color': 0xFF2196F3},
      {'icon': Icons.shopping_bag_outlined, 'label': 'Payment',       'color': 0xFF4CAF50},
      {'icon': Icons.account_balance_outlined,'label': 'Bank',        'color': 0xFFFF9800},
      {'icon': Icons.phone_android,         'label': 'Top-Up',        'color': 0xFF9C27B0},
      {'icon': Icons.receipt_long_outlined, 'label': 'Bills',         'color': 0xFF00BCD4},
      {'icon': Icons.savings_outlined,      'label': 'Savings',       'color': 0xFF795548},
      {'icon': Icons.more_horiz,            'label': 'More',          'color': 0xFF607D8B},
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, mainAxisSpacing: 16, crossAxisSpacing: 12, childAspectRatio: 0.8,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) {
        final a = actions[i];
        return Column(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: Color(a['color'] as int).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(a['icon'] as IconData, color: Color(a['color'] as int), size: 26),
          ),
          const SizedBox(height: 6),
          Text(a['label'] as String,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF555555)),
            maxLines: 2),
        ]);
      },
    );
  }

  Widget _buildTransactions() {
    final txns = [
      {'name': 'Rahim Ahmed',   'type': 'Send Money',    'amount': '-৳ 500',    'time': '2 hrs ago',   'icon': Icons.arrow_upward,   'color': 0xFFE53935},
      {'name': 'Grameenphone', 'type': 'Mobile Top-Up', 'amount': '-৳ 100',    'time': 'Yesterday',   'icon': Icons.phone_android,  'color': 0xFFE53935},
      {'name': 'Salary Credit','type': 'Bank Transfer',  'amount': '+৳ 15,000', 'time': '3 days ago',  'icon': Icons.arrow_downward, 'color': 0xFF43A047},
    ];
    return Column(
      children: txns.map((t) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Color(t['color'] as int).withOpacity(0.1), shape: BoxShape.circle,
            ),
            child: Icon(t['icon'] as IconData, color: Color(t['color'] as int), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t['name'] as String,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF222222))),
            const SizedBox(height: 2),
            Text(t['type'] as String,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(t['amount'] as String,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(t['color'] as int))),
            const SizedBox(height: 2),
            Text(t['time'] as String,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
          ]),
        ]),
      )).toList(),
    );
  }
}
