import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:joblogic_todo_app/core/theme/app_theme.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/pages/to_call_page.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/pages/to_buy_page.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/pages/to_sell_page.dart';
import 'package:joblogic_todo_app/features/sync/presentation/pages/sync_page.dart';
import 'package:joblogic_todo_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:joblogic_todo_app/features/home/presentation/widgets/module_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _cardAnimations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _cardAnimations = List.generate(4, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.15,
            0.4 + index * 0.15,
            curve: Curves.easeOutBack,
          ),
        ),
      );
    });

    _animationController.forward();
    context.read<HomeBloc>().add(LoadHomeData());
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.scaffoldBackground,
              AppTheme.primaryColor.withOpacity(0.05),
              AppTheme.scaffoldBackground,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              int toCallCount = 0;
              int toBuyCount = 0;
              int toSellCount = 0;
              int pendingSyncCount = 0;

              if (state is HomeLoaded) {
                toCallCount = state.toCallCount;
                toBuyCount = state.toBuyCount;
                toSellCount = state.toSellCount;
                pendingSyncCount = state.pendingSyncCount;
              }

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _buildHeader(),
                          const SizedBox(height: 8),
                          _buildSubtitle(),
                          const SizedBox(height: 40),
                          _buildModuleGrid(
                            toCallCount,
                            toBuyCount,
                            toSellCount,
                            pendingSyncCount,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [AppTheme.primaryColor, AppTheme.primaryLight],
      ).createShader(bounds),
      child: Text(
        'Joblogic Todo',
        style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'Manage your tasks efficiently',
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary,
          ),
    );
  }

  Widget _buildModuleGrid(
    int toCallCount,
    int toBuyCount,
    int toSellCount,
    int pendingSyncCount,
  ) {
    final modules = [
      ModuleData(
        title: 'To Call',
        subtitle: 'People to contact',
        count: toCallCount,
        icon: Icons.phone_outlined,
        color: AppTheme.toCallColor,
        gradient: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        onTap: () => _navigateTo(const ToCallPage()),
      ),
      ModuleData(
        title: 'To Buy',
        subtitle: 'Shopping list',
        count: toBuyCount,
        icon: Icons.shopping_bag_outlined,
        color: AppTheme.toBuyColor,
        gradient: const [Color(0xFF8B5CF6), Color(0xFFA855F7)],
        onTap: () => _navigateTo(const ToBuyPage()),
      ),
      ModuleData(
        title: 'To Sell',
        subtitle: 'Items for sale',
        count: toSellCount,
        icon: Icons.sell_outlined,
        color: AppTheme.toSellColor,
        gradient: const [Color(0xFFEC4899), Color(0xFFF472B6)],
        onTap: () => _navigateTo(const ToSellPage()),
      ),
      ModuleData(
        title: 'Sync',
        subtitle: pendingSyncCount > 0 ? '$pendingSyncCount pending' : 'All synced',
        count: pendingSyncCount,
        icon: Icons.sync_outlined,
        color: AppTheme.syncColor,
        gradient: const [Color(0xFF14B8A6), Color(0xFF2DD4BF)],
        onTap: () => _navigateTo(const SyncPage()),
        showBadge: pendingSyncCount > 0,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _cardAnimations[index],
          builder: (context, child) {
            return Transform.scale(
              scale: _cardAnimations[index].value,
              child: Opacity(
                opacity: _cardAnimations[index].value.clamp(0.0, 1.0),
                child: ModuleCard(data: modules[index]),
              ),
            );
          },
        );
      },
    );
  }

  void _navigateTo(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}

class ModuleData {
  final String title;
  final String subtitle;
  final int count;
  final IconData icon;
  final Color color;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool showBadge;

  ModuleData({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.icon,
    required this.color,
    required this.gradient,
    required this.onTap,
    this.showBadge = false,
  });
}

