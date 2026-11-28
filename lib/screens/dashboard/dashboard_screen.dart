import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/backend_config.dart';
import '../authentication/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  bool balanceVisible = true;
  String accountName = 'Velora Member';
  final _accountController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _transferSubmitting = false;

  @override
  void initState() {
    super.initState();
    BankState.instance.addListener(_onBankStateChanged);
    if (BackendConfig.isConfigured) _loadDashboardData();
  }

  void _onBankStateChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadDashboardData() async {
    try {
      await BankState.instance.load();
      final name = await AuthService.getName();
      if (mounted) setState(() => accountName = name);
    } catch (error) {
      if (mounted) _showMessage('Could not load account data: $error');
    }
  }

  @override
  void dispose() {
    BankState.instance.removeListener(_onBankStateChanged);
    _accountController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(child: _buildSelectedPage(isDesktop)),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildBottomNavigation(),
        );
      },
    );
  }

  Widget _buildSelectedPage(bool isDesktop) {
    switch (selectedIndex) {
      case 1:
        return _buildTransferPage(isDesktop);
      case 2:
        return _buildActivityPage(isDesktop);
      case 3:
        return _buildCardsPage(isDesktop);
      case 4:
        return _buildProfilePage(isDesktop);
      default:
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 42 : 22,
            vertical: 28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 36),
                  _buildWelcome(),
                  const SizedBox(height: 28),
                  _buildBalanceSection(),
                  const SizedBox(height: 32),
                  _buildQuickActions(),
                  const SizedBox(height: 36),
                  _buildOverview(isDesktop),
                  const SizedBox(height: 36),
                  _buildTransactions(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
    }
  }

  Widget _buildSidebar() {
    final items = [
      (Icons.grid_view_rounded, 'Overview'),
      (Icons.swap_horiz_rounded, 'Transfers'),
      (Icons.receipt_long_rounded, 'Transactions'),
      (Icons.credit_card_rounded, 'My Cards'),
      (Icons.pie_chart_outline_rounded, 'Analytics'),
    ];

    return Container(
      width: 255,
      color: AppColors.midnight,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: AppColors.midnight,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'velora',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 60),
          const Text(
            'MENU',
            style: TextStyle(
              color: AppColors.silver,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(items.length, (index) {
            final selected = selectedIndex == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() => selectedIndex = index);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.gold.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        items[index].$1,
                        size: 20,
                        color: selected ? AppColors.gold : AppColors.silver,
                      ),
                      const SizedBox(width: 14),
                      Text(
                        items[index].$2,
                        style: TextStyle(
                          color: selected ? AppColors.gold : Colors.white70,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          const Divider(color: Colors.white12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.darkSurface,
              child: Icon(Icons.person, color: AppColors.gold),
            ),
            title: Text(
              accountName,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text(
              'Premium Member',
              style: TextStyle(color: AppColors.silver, fontSize: 11),
            ),
            trailing: const Icon(Icons.more_vert, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Text(
          'Good morning 👋',
          style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
        ),
        const Spacer(),
        IconButton(
          onPressed: _showSearch,
          icon: const Icon(Icons.search_rounded),
        ),
        IconButton(
          onPressed: _showNotifications,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.navy,
          child: Text(
            accountName.isEmpty ? 'N' : accountName[0].toUpperCase(),
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your money,',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 30,
            fontWeight: FontWeight.w400,
            letterSpacing: -1,
          ),
        ),
        const Text(
          'your world.',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Here is what is happening with your finances.',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildBalanceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF17263D), Color(0xFF080D16)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.midnight.withValues(alpha: 0.16),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'TOTAL ACCOUNT BALANCE',
                style: TextStyle(
                  color: AppColors.silver,
                  fontSize: 11,
                  letterSpacing: 1.7,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  setState(() => balanceVisible = !balanceVisible);
                },
                icon: Icon(
                  balanceVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.silver,
                  size: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              balanceVisible
                  ? 'KES ${BankState.instance.balance.toStringAsFixed(2).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}'
                  : 'KES ••••••••',
              key: ValueKey(balanceVisible),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.gold,
                size: 17,
              ),
              const SizedBox(width: 6),
              const Text(
                'Demo ledger balance',
                style: TextStyle(
                  color: AppColors.silver,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.account_balance_rounded,
                color: AppColors.gold,
                size: 34,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(height: 1, color: Colors.white12),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _balanceDetail(
                'DEMO ACCOUNT NUMBER',
                BankState.instance.accountNumber.isEmpty
                    ? 'Loading...'
                    : BankState.instance.accountNumber,
              ),
              _balanceDetail('ACCOUNT TYPE', 'Demo'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.silver,
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      (Icons.arrow_upward_rounded, 'Send', AppColors.midnight),
      (Icons.arrow_downward_rounded, 'Receive', AppColors.success),
      (Icons.receipt_long_rounded, 'Pay bills', AppColors.gold),
      (Icons.more_horiz_rounded, 'More', AppColors.navy),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: actions.map((action) {
            return Expanded(
              child: InkWell(
                onTap: () {
                  switch (action.$2) {
                    case 'Send':
                      setState(() => selectedIndex = 1);
                      break;
                    case 'Receive':
                      _showReceiveDialog();
                      break;
                    case 'Pay bills':
                      _showPayBillsDialog();
                      break;
                    default:
                      setState(() => selectedIndex = 4);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: action.$3 == AppColors.gold
                            ? AppColors.gold.withValues(alpha: 0.16)
                            : action.$3.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        action.$1,
                        color: action.$3 == AppColors.gold
                            ? const Color(0xFF9B762F)
                            : action.$3,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      action.$2,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOverview(bool isDesktop) {
    final now = DateTime.now();
    final monthTransactions = BankState.instance.transactions.where(
      (transaction) =>
          transaction.createdAt.year == now.year &&
          transaction.createdAt.month == now.month,
    );
    final received = monthTransactions
        .where((transaction) => transaction.amount > 0)
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    final sent = monthTransactions
        .where((transaction) => transaction.amount < 0)
        .fold<double>(
          0,
          (total, transaction) => total + transaction.amount.abs(),
        );
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _overviewCard(
          'Demo received this month',
          'KES ${received.toStringAsFixed(2)}',
          'From incoming transfers',
          Icons.south_west_rounded,
          AppColors.success,
        ),
        _overviewCard(
          'Demo sent this month',
          'KES ${sent.toStringAsFixed(2)}',
          'From outgoing transfers',
          Icons.north_east_rounded,
          AppColors.danger,
        ),
      ],
    );
  }

  Widget _overviewCard(
    String title,
    String amount,
    String detail,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 245,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
              Icon(icon, color: color, size: 19),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactions() {
    final transactions = BankState.instance.transactions.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent transactions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => selectedIndex = 2),
              child: const Text(
                'View all',
                style: TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: transactions.isEmpty
                ? [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Your transactions will appear here.',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    ),
                  ]
                : transactions.map(_buildTransactionRow).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionRow(BankTransaction transaction) {
    final isIncome = transaction.amount > 0;
    final color = isIncome
        ? AppColors.success
        : transaction.category == 'Transfer'
        ? AppColors.midnight
        : AppColors.danger;
    return _buildActivityRow(
      name: transaction.name,
      date: transaction.date,
      amount:
          '${isIncome ? '+' : '-'} KES ${transaction.amount.abs().toStringAsFixed(2)}',
      icon: isIncome
          ? Icons.account_balance_wallet_rounded
          : transaction.category == 'Transfer'
          ? Icons.swap_horiz_rounded
          : Icons.receipt_long_rounded,
      color: color,
      isIncome: isIncome,
    );
  }

  Widget _buildPageHeader(String title, {bool showBack = false}) {
    return Row(
      children: [
        if (showBack)
          IconButton(
            onPressed: () => setState(() => selectedIndex = 0),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
        ),
        IconButton(
          onPressed: _showNotifications,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
      ],
    );
  }

  Widget _buildTransferPage(bool isDesktop) {
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Send money',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        _buildTextField(
          controller: _accountController,
          label: 'Recipient Velora account number',
          icon: Icons.account_balance_outlined,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _amountController,
          label: 'Amount (KES)',
          icon: Icons.payments_outlined,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 14),
        _buildTextField(
          controller: _noteController,
          label: 'Message (optional)',
          icon: Icons.note_alt_outlined,
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _transferSubmitting ? null : _submitTransfer,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.midnight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _transferSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 42 : 22,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1250),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader('Transfers'),
              const SizedBox(height: 28),
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: _panelDecoration(),
                        child: form,
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(width: 380, child: _buildTransferSummary()),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _panelDecoration(),
                  child: form,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransferSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navy, AppColors.midnight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AVAILABLE BALANCE',
            style: TextStyle(
              color: AppColors.silver,
              fontSize: 10,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'KES ${BankState.instance.balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white12),
          const SizedBox(height: 18),
          _summaryRow('Transfer fee', 'KES 0'),
          const SizedBox(height: 12),
          _summaryRow('Processing time', 'Instant'),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.silver, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.divider),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _submitTransfer() async {
    final account = _accountController.text.trim();
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', ''),
    );

    if (account.isEmpty || amount == null || amount <= 0) {
      _showMessage('Enter a recipient account number and valid amount.');
      return;
    }
    if (amount > BankState.instance.balance) {
      _showMessage('Insufficient account balance.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Confirm transfer'),
        content: Text(
          'Send KES ${amount.toStringAsFixed(2)} to Velora account $account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.midnight,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _transferSubmitting = true);
    try {
      await BankState.instance.transfer(
        recipientAccount: account,
        amount: amount,
        note: _noteController.text,
      );
    } catch (error) {
      _showMessage('Transfer failed: $error');
      return;
    } finally {
      if (mounted) setState(() => _transferSubmitting = false);
    }
    if (!mounted) return;
    _accountController.clear();
    _amountController.clear();
    _noteController.clear();
    _showMessage('Transfer of KES ${amount.toStringAsFixed(2)} completed.');
  }

  Widget _buildActivityPage(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 42 : 22,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1250),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader('Activity'),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: _panelDecoration(),
                child: Column(
                  children: BankState.instance.transactions.isEmpty
                      ? const [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'Your transactions will appear here.',
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                          ),
                        ]
                      : BankState.instance.transactions
                            .map(_buildTransactionRow)
                            .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityRow({
    required String name,
    required String date,
    required String amount,
    required IconData icon,
    required Color color,
    required bool isIncome,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: isIncome ? AppColors.success : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardsPage(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 42 : 22,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1250),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader('My cards'),
              const SizedBox(height: 28),
              Container(
                width: isDesktop ? 420 : double.infinity,
                height: 240,
                padding: const EdgeInsets.all(26),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.navy, AppColors.midnight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'VELORA DEMO CARD',
                            style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        Icon(Icons.contactless_rounded, color: Colors.white70),
                      ],
                    ),
                    const Spacer(),
                    const Text(
                      '••••  ••••  ••••  ••••',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      accountName.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.silver,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _cardAction(Icons.lock_outline_rounded, 'Freeze card'),
                  _cardAction(Icons.pin_outlined, 'Change PIN'),
                  _cardAction(Icons.receipt_long_outlined, 'Card details'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardAction(IconData icon, String label) {
    return InkWell(
      onTap: () => _showMessage(
        'Card controls are visual placeholders; no real card is connected.',
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        decoration: _panelDecoration(),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.midnight),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePage(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 42 : 22,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader('Profile'),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: _panelDecoration(),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.navy,
                      child: Text(
                        accountName.isEmpty
                            ? 'N'
                            : accountName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            accountName,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Premium Member',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: _panelDecoration(),
                child: Column(
                  children: [
                    _profileTile(
                      Icons.person_outline_rounded,
                      'Personal details',
                    ),
                    _profileTile(Icons.lock_outline_rounded, 'Security'),
                    _profileTile(Icons.notifications_outlined, 'Notifications'),
                    _profileTile(
                      Icons.help_outline_rounded,
                      'Help and support',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileTile(IconData icon, String label) {
    return ListTile(
      leading: Icon(icon, color: AppColors.midnight),
      title: Text(
        label,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _showMessage('$label opened.'),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.midnight,
      ),
    );
  }

  void _showSearch() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Search Velora'),
        content: const TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Transactions, cards, recipients',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    final recent = BankState.instance.transactions.take(5).toList();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Notifications'),
        content: recent.isEmpty
            ? const Text('No transaction notifications yet.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: recent
                    .map(
                      (transaction) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(transaction.name),
                        subtitle: Text(transaction.date),
                        trailing: Text(
                          '${transaction.amount >= 0 ? '+' : '-'}KES '
                          '${transaction.amount.abs().toStringAsFixed(2)}',
                        ),
                      ),
                    )
                    .toList(),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showReceiveDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Receive money'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share this account number:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            SelectableText(
              BankState.instance.accountNumber,
              style: TextStyle(fontSize: 20, letterSpacing: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showPayBillsDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Bill payments'),
        content: const Text(
          'Bill payments are not connected in this demo. No payment will be sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      (Icons.grid_view_rounded, 'Home'),
      (Icons.swap_horiz_rounded, 'Transfers'),
      (Icons.receipt_long_rounded, 'Activity'),
      (Icons.credit_card_rounded, 'Cards'),
      (Icons.person_outline_rounded, 'Profile'),
    ];

    return NavigationBar(
      selectedIndex: selectedIndex,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.gold.withValues(alpha: 0.17),
      onDestinationSelected: (index) {
        setState(() => selectedIndex = index);
      },
      destinations: items.map((item) {
        return NavigationDestination(icon: Icon(item.$1), label: item.$2);
      }).toList(),
    );
  }
}
