import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_trip_planner/core/theme/app_theme.dart';
import 'package:smart_trip_planner/features/trips/bloc/trip_detail_bloc.dart';
import 'package:smart_trip_planner/features/trips/screens/add_itinerary_screen.dart';
import 'package:smart_trip_planner/features/expenses/screens/add_expense_screen.dart';
import 'package:smart_trip_planner/features/polls/screens/create_poll_screen.dart';
import 'package:smart_trip_planner/features/auth/models/user.dart';
import 'package:smart_trip_planner/features/chat/screens/chat_screen.dart';
import 'package:smart_trip_planner/features/trips/bloc/trips_bloc.dart';
import 'package:go_router/go_router.dart';

class TripDetailScreen extends StatefulWidget {
  final int tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    context.read<TripDetailBloc>().add(LoadTripDetail(widget.tripId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppTheme.surfaceColor, // Removed to allow Theme to handle it
      body: BlocBuilder<TripDetailBloc, TripDetailState>(
        builder: (context, state) {
          if (state is TripDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TripDetailLoaded) {
            return _buildContent(state);
          } else if (state is TripDetailError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return Container();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          switch (_tabController.index) {
            case 0:
              _showAddItineraryDialog();
              break;
            case 1:
              _addExpense();
              break;
            case 2:
              _createPoll();
              break;
            case 3:
              _openChat();
              break;
          }
        },
        backgroundColor: AppTheme.secondaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildContent(TripDetailLoaded state) {
    return NestedScrollView(
      controller: _scrollController,
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: AppTheme.surfaceColor,
            elevation: 0,
            iconTheme: IconThemeData(
              color: innerBoxIsScrolled ? Colors.black : Colors.white,
            ),
            actions: [
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert,
                    color: innerBoxIsScrolled ? Colors.black : Colors.white),
                onSelected: (value) {
                  if (value == 'delete') {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Trip'),
                        content: const Text(
                            'Are you sure you want to delete this trip? This action cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              context
                                  .read<TripsBloc>()
                                  .add(DeleteTrip(widget.tripId));
                              // Also navigate back to list
                              context.go('/trips');
                            },
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Trip',
                            style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground
              ],
              title: Text(
                state.trip.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: innerBoxIsScrolled ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800', // Dynamic image ideally
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: AppTheme.secondaryColor,
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.textGrey,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(text: 'Plan'),
                    Tab(text: 'Money'),
                    Tab(text: 'Polls'),
                    Tab(text: 'Chat'),
                  ],
                  onTap: (index) {
                    setState(() {}); // Rebuild FAB
                  },
                ),
              ),
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildItineraryTab(state.itinerary),
          _buildExpensesTab(state.expenses),
          _buildPollsTab(state.polls),
          _buildChatTab(),
        ],
      ),
    );
  }

  // ... [Keep helper methods _showAddItineraryDialog, _addExpense, _createPoll, _openChat same as before but ensure async mounting checks]

  void _showAddItineraryDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<TripDetailBloc>(),
          child: AddItineraryScreen(tripId: widget.tripId),
        ),
      ),
    );
  }

  Future<void> _addExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          final tripState = context.read<TripDetailBloc>().state;
          List<User> collaborators = [];
          if (tripState is TripDetailLoaded) {
            collaborators = tripState.trip.collaborators;
          }
          return AddExpenseScreen(
              tripId: widget.tripId, collaborators: collaborators);
        },
      ),
    );
    if (result != null && mounted) {
      if (!mounted) return;
      context
          .read<TripDetailBloc>()
          .add(AddExpenseEvent(widget.tripId, result));
    }
  }

  Future<void> _createPoll() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePollScreen(tripId: widget.tripId),
      ),
    );
    if (result != null && mounted) {
      if (!mounted) return;
      context
          .read<TripDetailBloc>()
          .add(CreatePollEvent(widget.tripId, result));
    }
  }

  void _openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ChatScreen(tripId: widget.tripId)),
    );
  }

  // --- Tab Builders ---

  Widget _buildItineraryTab(List<dynamic> itinerary) {
    if (itinerary.isEmpty) {
      return _buildEmptyState(
          Icons.event_note, 'No plans yet', 'Add your first activity!');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: itinerary.length,
      itemBuilder: (context, index) {
        final item = itinerary[index];
        final startTime = DateTime.parse(item['start_time']);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline line
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: AppTheme.secondaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Content Card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('h:mm a').format(startTime),
                                  style: const TextStyle(
                                    color: AppTheme.secondaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM d, y').format(startTime),
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color
                                        ?.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.redAccent, size: 20),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor:
                                        Theme.of(context).cardTheme.color,
                                    title: const Text('Delete Activity'),
                                    content: const Text(
                                        'Are you sure you want to delete this activity?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          context.read<TripDetailBloc>().add(
                                              DeleteItineraryItem(
                                                  widget.tripId, item['id']));
                                        },
                                        child: const Text('Delete',
                                            style:
                                                TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['title'] ?? 'Untitled',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (item['description'] != null &&
                            item['description'].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              item['description'],
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExpensesTab(List<dynamic> expenses) {
    if (expenses.isEmpty) {
      return _buildEmptyState(
          Icons.wallet, 'No expenses', 'Track spending easily');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        final amount = double.tryParse(expense['amount'].toString()) ?? 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  const Icon(Icons.receipt_long, color: AppTheme.primaryColor),
            ),
            title: Text(expense['title'] ?? 'Expense',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle:
                expense['split_count'] != null && expense['split_count'] > 1
                    ? Text("${expense['split_count']} people split",
                        style: Theme.of(context).textTheme.bodyMedium)
                    : null,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "\$${amount.toStringAsFixed(2)}",
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Theme.of(context).cardTheme.color,
                        title: const Text('Delete Expense'),
                        content: const Text(
                            'Are you sure you want to delete this expense?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              context.read<TripDetailBloc>().add(
                                  DeleteExpenseEvent(
                                      widget.tripId, expense['id']));
                            },
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPollsTab(List<dynamic> polls) {
    if (polls.isEmpty) {
      return _buildEmptyState(Icons.poll, 'No polls', 'Decide together');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: polls.length,
      itemBuilder: (context, index) {
        final poll = polls[index];
        return Card(
          color: Theme.of(context).cardTheme.color,
          elevation: 4,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(poll['question'],
                        style: Theme.of(context).textTheme.titleMedium),
                    IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 20),
                        onPressed: () {
                          context
                              .read<TripDetailBloc>()
                              .add(DeletePollEvent(widget.tripId, poll['id']));
                        })
                  ],
                ),
                const SizedBox(height: 16),
                ...List.generate((poll['options'] as List).length, (i) {
                  final option = poll['options'][i];
                  final isSelected = option['voted_by_user'] ?? false;
                  final votes = option['vote_count'] ?? 0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: InkWell(
                      onTap: () {
                        context.read<TripDetailBloc>().add(VotePollEvent(
                            widget.tripId, poll['id'], option['id']));
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.secondaryColor.withValues(alpha: 0.1)
                              : Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white.withValues(
                                      alpha: 0.05) // Dark mode fallback
                                  : Colors.grey.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.secondaryColor
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(option['text'],
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppTheme.secondaryColor
                                      : Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color, // Adaptive text color
                                )),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.secondaryColor
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "$votes",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black54, // Keep visible on grey
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatTab() {
    return _buildEmptyState(
        Icons.chat_bubble_outline, 'Chat coming soon', 'Stay tuned!');
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(title,
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }
}
