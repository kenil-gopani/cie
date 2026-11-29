import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const RestaurantTycoonApp());

class RestaurantTycoonApp extends StatelessWidget {
  const RestaurantTycoonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant Tycoon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF38B3A)),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const TycoonScreen(),
    );
  }
}

class TycoonScreen extends StatefulWidget {
  const TycoonScreen({super.key});

  @override
  State<TycoonScreen> createState() => _TycoonScreenState();
}

class _TycoonScreenState extends State<TycoonScreen> {
  int coins = 250;
  int reputation = 1;
  int customers = 0;
  int ingredientLevel = 1;
  int kitchenLevel = 1;
  int diningLevel = 1;
  int idleRate = 4;
  bool cooking = false;
  bool orderReady = false;
  Timer? timer;

  final List<String> meals = ['Burger', 'Pizza', 'Tacos', 'Pasta'];
  int mealIndex = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() {
        coins += idleRate;
        customers += reputation;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startOrder() {
    if (cooking || orderReady) return;
    setState(() => cooking = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        cooking = false;
        orderReady = true;
      });
    });
  }

  void serveOrder() {
    if (!orderReady) return;
    setState(() {
      coins += 24 + (kitchenLevel * 8);
      reputation = (reputation + 1).clamp(1, 5);
      customers++;
      orderReady = false;
      mealIndex = (mealIndex + 1) % meals.length;
    });
  }

  bool upgrade(String type) {
    final costs = {
      'ingredients': 160 * ingredientLevel,
      'kitchen': 220 * kitchenLevel,
      'dining': 300 * diningLevel,
      'idle': 180 * (idleRate ~/ 4),
    };
    final cost = costs[type]!;
    if (coins < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Need $cost coins')),
      );
      return false;
    }
    setState(() {
      coins -= cost;
      if (type == 'ingredients') {
        ingredientLevel++;
      } else if (type == 'kitchen') {
        kitchenLevel++;
        idleRate += 2;
      } else if (type == 'dining') {
        diningLevel++;
        reputation = (reputation + 1).clamp(1, 5);
      } else {
        idleRate += 4;
      }
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final progress = reputation / 5;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF38B3A),
        foregroundColor: Colors.white,
        title: const Text('Restaurant Tycoon'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.monetization_on, size: 18), const SizedBox(width: 4), Text('$coins')]),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: _statCard('Customers', '$customers', Icons.people_alt)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('Idle / 2 sec', '+$idleRate', Icons.timer)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('Rating', '$reputation/5', Icons.star)),
            ]),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: const Color(0xFFE9DCC9),
                color: const Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 230,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE3B3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFEBC58F), width: 2),
              ),
              child: Stack(alignment: Alignment.center, children: [
                Positioned(top: 18, left: 20, child: _window()),
                Positioned(right: 25, bottom: 25, child: _table()),
                Positioned(left: 28, bottom: 24, child: _counter()),
                Positioned(top: 35, right: 30, child: _chef()),
                if (cooking) Positioned(bottom: 16, child: _cookingIndicator()),
                if (orderReady) Positioned(bottom: 62, child: _readyOrder()),
              ]),
            ),
            const SizedBox(height: 16),
            _actionButton(
              label: cooking ? 'Cooking...' : orderReady ? 'Serve ${meals[mealIndex]}' : 'Take ${meals[mealIndex]} order',
              icon: cooking ? Icons.local_fire_department : orderReady ? Icons.room_service : Icons.receipt_long,
              color: cooking ? Colors.orange : orderReady ? const Color(0xFF4CAF50) : const Color(0xFFF38B3A),
              onTap: orderReady ? serveOrder : startOrder,
            ),
            const SizedBox(height: 20),
            Text('Manage Restaurant', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _upgradeCard('Ingredients', 'Quality level $ingredientLevel', Icons.inventory_2, 'ingredients', 160 * ingredientLevel),
            _upgradeCard('Kitchen', 'Kitchen level $kitchenLevel', Icons.soup_kitchen, 'kitchen', 220 * kitchenLevel),
            _upgradeCard('Dining Room', 'Expansion level $diningLevel', Icons.table_restaurant, 'dining', 300 * diningLevel),
            _upgradeCard('Advertising', 'Idle income level ${idleRate ~/ 4}', Icons.campaign, 'idle', 180 * (idleRate ~/ 4)),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x15000000), blurRadius: 8)]),
      child: Column(children: [Icon(icon, color: const Color(0xFFF38B3A)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey))]),
    );
  }

  Widget _window() => Container(width: 70, height: 55, decoration: BoxDecoration(color: const Color(0xFF93D4E8), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 5)), child: const Icon(Icons.wb_sunny, color: Color(0xFFFFC94A)));
  Widget _table() => Container(width: 65, height: 65, decoration: const BoxDecoration(color: Color(0xFFB86B40), shape: BoxShape.circle), child: const Icon(Icons.restaurant, color: Colors.white));
  Widget _counter() => Container(width: 96, height: 70, decoration: BoxDecoration(color: const Color(0xFFCD8D65), borderRadius: BorderRadius.circular(10)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.local_cafe, color: Colors.white), Text('COUNTER', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold))]));
  Widget _chef() => Container(width: 64, height: 64, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.person, size: 48, color: Color(0xFFF38B3A)));
  Widget _cookingIndicator() => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: const Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 8), Text('Preparing')])));
  Widget _readyOrder() => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFF4CAF50), borderRadius: BorderRadius.circular(16)), child: Text('Ready: ${meals[mealIndex]}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));

  Widget _actionButton({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return SizedBox(width: double.infinity, height: 54, child: ElevatedButton.icon(onPressed: cooking ? null : onTap, icon: Icon(icon), label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))));
  }

  Widget _upgradeCard(String title, String subtitle, IconData icon, String type, int cost) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 6)]),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFFFFE8D0), foregroundColor: const Color(0xFFF38B3A), child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: ElevatedButton(onPressed: () => upgrade(type), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF38B3A), foregroundColor: Colors.white), child: Text('🪙 $cost')),
      ),
    );
  }
}
