import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_trip_planner/core/services/api_service.dart';
import 'package:smart_trip_planner/core/services/storage_service.dart';
import 'package:smart_trip_planner/features/auth/bloc/auth_bloc.dart';
import 'package:smart_trip_planner/features/auth/data/auth_repository.dart';
import 'package:smart_trip_planner/features/auth/screens/login_screen.dart';
import 'package:smart_trip_planner/features/auth/screens/register_screen.dart';
import 'package:smart_trip_planner/features/trips/bloc/trip_detail_bloc.dart';
import 'package:smart_trip_planner/core/theme/app_theme.dart';
import 'package:smart_trip_planner/features/chat/data/chat_repository.dart';

import 'package:smart_trip_planner/features/trips/bloc/trips_bloc.dart';
import 'package:smart_trip_planner/features/trips/data/itinerary_repository.dart';
import 'package:smart_trip_planner/features/expenses/data/expense_repository.dart';
import 'package:smart_trip_planner/features/polls/data/poll_repository.dart';
import 'package:smart_trip_planner/features/trips/data/trip_repository.dart';
import 'package:smart_trip_planner/features/trips/screens/create_trip_screen.dart';
import 'package:smart_trip_planner/features/trips/screens/trip_detail_screen.dart';
import 'package:smart_trip_planner/features/trips/screens/trips_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = StorageService();
  await storageService.init();
  final apiService = ApiService(storageService);
  final authRepository = AuthRepository(apiService, storageService);
  final tripRepository = TripRepository(apiService);
  final itineraryRepository = ItineraryRepository(apiService);
  final expenseRepository = ExpenseRepository(apiService);
  final pollRepository = PollRepository(apiService);
  final chatRepository = ChatRepository(apiService);

  runApp(SmartTripApp(
    authRepository: authRepository,
    tripRepository: tripRepository,
    itineraryRepository: itineraryRepository,
    expenseRepository: expenseRepository,
    pollRepository: pollRepository,
    chatRepository: chatRepository,
  ));
}

class SmartTripApp extends StatelessWidget {
  final AuthRepository authRepository;
  final TripRepository tripRepository;
  final ItineraryRepository itineraryRepository;
  final ExpenseRepository expenseRepository;
  final PollRepository pollRepository;
  final ChatRepository chatRepository;

  const SmartTripApp({
    super.key,
    required this.authRepository,
    required this.tripRepository,
    required this.itineraryRepository,
    required this.expenseRepository,
    required this.pollRepository,
    required this.chatRepository,
  });

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/trips',
          builder: (context, state) => const TripsListScreen(),
        ),
        GoRoute(
          path: '/create-trip',
          builder: (context, state) => const CreateTripScreen(),
        ),
        GoRoute(
          path: '/trips/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return TripDetailScreen(tripId: id);
          },
        ),
      ],
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: tripRepository),
        RepositoryProvider.value(value: itineraryRepository),
        RepositoryProvider.value(value: expenseRepository),
        RepositoryProvider.value(value: pollRepository),
        RepositoryProvider.value(value: chatRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AuthBloc(authRepository)),
          BlocProvider(create: (context) => TripsBloc(tripRepository)),
          BlocProvider(
              create: (context) => TripDetailBloc(itineraryRepository,
                  tripRepository, expenseRepository, pollRepository)),
        ],
        child: MaterialApp.router(
          title: 'Smart Trip Planner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: router,
        ),
      ),
    );
  }
}
