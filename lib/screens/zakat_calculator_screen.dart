import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  final _cashController = TextEditingController();
  final _goldController = TextEditingController();
  final _silverController = TextEditingController();
  final _savingsController = TextEditingController();
  final _stocksController = TextEditingController();
  final _debtsController = TextEditingController();
  final _goldPriceController = TextEditingController(text: '5000');
  final _silverPriceController = TextEditingController(text: '65');
  final _businessController = TextEditingController();

  double _zakatDue = 0;
  double _totalAssets = 0;
  double _nishab = 0;
  bool _calculated = false;

  // Nisab thresholds
  // Gold nisab: 85 grams of gold
  // Silver nisab: 595 grams of silver (we use the lower of the two for the poor)

  void _calculate() {
    double cash = double.tryParse(_cashController.text) ?? 0;
    double goldGrams = double.tryParse(_goldController.text) ?? 0;
    double silverGrams = double.tryParse(_silverController.text) ?? 0;
    double savings = double.tryParse(_savingsController.text) ?? 0;
    double stocks = double.tryParse(_stocksController.text) ?? 0;
    double debts = double.tryParse(_debtsController.text) ?? 0;
    double business = double.tryParse(_businessController.text) ?? 0;
    double goldPricePerGram = double.tryParse(_goldPriceController.text) ?? 0;
    double silverPricePerGram = double.tryParse(_silverPriceController.text) ?? 0;

    double goldValue = goldGrams * goldPricePerGram;
    double silverValue = silverGrams * silverPricePerGram;
    double totalAssets = cash + goldValue + silverValue + savings + stocks + business;
    double zakatableAmount = totalAssets - debts;

    // Nisab based on gold (85 grams) or silver (595 grams) — use whichever is lower
    double goldNisab = 85 * goldPricePerGram;
    double silverNisab = 595 * silverPricePerGram;
    double nisab = silverNisab < goldNisab ? silverNisab : goldNisab;

    double zakat = 0;
    if (zakatableAmount >= nisab && zakatableAmount > 0) {
      zakat = zakatableAmount * 0.025; // 2.5%
    }

    setState(() {
      _totalAssets = zakatableAmount;
      _nishab = nisab;
      _zakatDue = zakat;
      _calculated = true;
    });
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(2)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(2)}K';
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Zakat Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF1B5E20).withOpacity(0.3), const Color(0xFF0A3D0F).withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info, color: Color(0xFF1B5E20)),
                      const SizedBox(width: 8),
                      Text('About Zakat',
                          style: GoogleFonts.amiri(
                              fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Zakat is 2.5% of your qualifying wealth held for one lunar year (Hawl), '
                    'if it exceeds the Nisab threshold.\n\n'
                    'Nisab: 85g gold OR 595g silver (whichever is lower benefits the poor).\n'
                    'Enter your assets to calculate your Zakat obligation.',
                    style: TextStyle(fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Asset inputs
            _buildSection(theme, 'Assets', Icons.account_balance_wallet, const Color(0xFF1B5E20)),
            _buildInput(_cashController, 'Cash on Hand', '₦', Icons.money),
            _buildInput(_savingsController, 'Bank Savings', '₦', Icons.account_balance),
            _buildInput(_businessController, 'Business Inventory Value', '₦', Icons.store),
            _buildInput(_stocksController, 'Stocks & Investments', '₦', Icons.trending_up),
            const SizedBox(height: 16),
            // Gold & Silver
            _buildSection(theme, 'Gold & Silver', Icons.star, const Color(0xFFFFD700)),
            _buildInput(_goldPriceController, 'Gold Price per Gram (₦)', '₦', Icons.attach_money),
            _buildInput(_goldController, 'Gold You Own (grams)', 'g', Icons.star),
            _buildInput(_silverPriceController, 'Silver Price per Gram (₦)', '₦', Icons.attach_money),
            _buildInput(_silverController, 'Silver You Own (grams)', 'g', Icons.star),
            const SizedBox(height: 16),
            // Liabilities
            _buildSection(theme, 'Liabilities (Deductible)', Icons.remove_circle, Colors.red),
            _buildInput(_debtsController, 'Outstanding Debts', '₦', Icons.money_off),
            const SizedBox(height: 24),
            // Calculate button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate Zakat', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Results
            if (_calculated) _buildResults(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(ThemeData theme, String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, String prefix, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          prefixText: prefix == '₦' ? '₦ ' : null,
          suffixText: prefix == 'g' ? ' g' : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildResults(ThemeData theme) {
    bool aboveNisab = _totalAssets >= _nishab;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: aboveNisab
              ? [const Color(0xFF1B5E20), const Color(0xFF2E7D32)]
              : [Colors.grey[700]!, Colors.grey[800]!],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: aboveNisab ? const Color(0xFF1B5E20).withOpacity(0.3) : Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            aboveNisab ? 'Zakat is Due' : 'Below Nisab',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (aboveNisab) ...[
            Text(
              '₦${_zakatDue.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '2.5% of your qualifying wealth',
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
            ),
          ] else ...[
            const Icon(Icons.check_circle, color: Colors.white, size: 48),
            const SizedBox(height: 8),
            Text(
              'No Zakat required',
              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          // Breakdown
          _buildResultRow('Total Zakatable Assets', '₦${_totalAssets.toStringAsFixed(2)}'),
          _buildResultRow('Nisab Threshold', '₦${_nishab.toStringAsFixed(2)}'),
          _buildResultRow('Zakat Rate', '2.5%'),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
