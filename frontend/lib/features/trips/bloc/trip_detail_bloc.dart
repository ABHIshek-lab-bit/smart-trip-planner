import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:smart_trip_planner/features/trips/data/trip_repository.dart';
import 'package:smart_trip_planner/features/trips/data/itinerary_repository.dart';
import 'package:smart_trip_planner/features/trips/models/trip.dart';

import 'package:smart_trip_planner/features/expenses/data/expense_repository.dart';
import 'package:smart_trip_planner/features/polls/data/poll_repository.dart';

// Events
abstract class TripDetailEvent extends Equatable {
  const TripDetailEvent();
  @override
  List<Object> get props => [];
}

class LoadTripDetail extends TripDetailEvent {
  final int tripId;
  const LoadTripDetail(this.tripId);
  @override
  List<Object> get props => [tripId];
}

class ReorderItinerary extends TripDetailEvent {
  final int oldIndex;
  final int newIndex;
  const ReorderItinerary(this.oldIndex, this.newIndex);
  @override
  List<Object> get props => [oldIndex, newIndex];
}

class AddItineraryItem extends TripDetailEvent {
  final int tripId;
  final String title;
  final String description;
  final DateTime startTime;
  const AddItineraryItem(
      this.tripId, this.title, this.description, this.startTime);
  @override
  List<Object> get props => [tripId, title, description, startTime];
}

class DeleteItineraryItem extends TripDetailEvent {
  final int tripId;
  final int itemId;
  const DeleteItineraryItem(this.tripId, this.itemId);
  @override
  List<Object> get props => [tripId, itemId];
}

class UpdateItineraryItem extends TripDetailEvent {
  final int tripId;
  final int itemId;
  final Map<String, dynamic> data;
  const UpdateItineraryItem(this.tripId, this.itemId, this.data);
  @override
  List<Object> get props => [tripId, itemId, data];
}

class AddExpenseEvent extends TripDetailEvent {
  final int tripId;
  final Map<String, dynamic> expenseData;
  const AddExpenseEvent(this.tripId, this.expenseData);
  @override
  List<Object> get props => [tripId, expenseData];
}

class DeleteExpenseEvent extends TripDetailEvent {
  final int tripId;
  final int expenseId;
  const DeleteExpenseEvent(this.tripId, this.expenseId);
  @override
  List<Object> get props => [tripId, expenseId];
}

class CreatePollEvent extends TripDetailEvent {
  final int tripId;
  final Map<String, dynamic> pollData;
  const CreatePollEvent(this.tripId, this.pollData);
  @override
  List<Object> get props => [tripId, pollData];
}

class DeletePollEvent extends TripDetailEvent {
  final int tripId;
  final int pollId;
  const DeletePollEvent(this.tripId, this.pollId);
  @override
  List<Object> get props => [tripId, pollId];
}

class VotePollEvent extends TripDetailEvent {
  final int tripId;
  final int pollId;
  final int optionId;
  const VotePollEvent(this.tripId, this.pollId, this.optionId);
  @override
  List<Object> get props => [tripId, pollId, optionId];
}

// States
abstract class TripDetailState extends Equatable {
  const TripDetailState();
  @override
  List<Object> get props => [];
}

class TripDetailInitial extends TripDetailState {}

class TripDetailLoading extends TripDetailState {}

class TripDetailLoaded extends TripDetailState {
  final Trip trip;
  final List<dynamic> itinerary;
  final List<dynamic> expenses;
  final List<dynamic> polls;

  const TripDetailLoaded(this.trip, this.itinerary,
      {this.expenses = const [], this.polls = const []});
  @override
  List<Object> get props => [trip, itinerary, expenses, polls];
}

class TripDetailError extends TripDetailState {
  final String message;
  const TripDetailError(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class TripDetailBloc extends Bloc<TripDetailEvent, TripDetailState> {
  final ItineraryRepository _itineraryRepository;
  final TripRepository _tripRepository;
  final ExpenseRepository _expenseRepository;
  final PollRepository _pollRepository;

  TripDetailBloc(this._itineraryRepository, this._tripRepository,
      this._expenseRepository, this._pollRepository)
      : super(TripDetailInitial()) {
    on<LoadTripDetail>(_onLoadTripDetail);
    on<ReorderItinerary>(_onReorderItinerary);
    on<AddItineraryItem>(_onAddItineraryItem);
    on<DeleteItineraryItem>(_onDeleteItineraryItem);
    on<UpdateItineraryItem>(_onUpdateItineraryItem);
    on<AddExpenseEvent>(_onAddExpense);
    on<DeleteExpenseEvent>(_onDeleteExpense);
    on<CreatePollEvent>(_onCreatePoll);
    on<DeletePollEvent>(_onDeletePoll);
    on<VotePollEvent>(_onVotePoll);
  }

  Future<void> _onLoadTripDetail(
      LoadTripDetail event, Emitter<TripDetailState> emit) async {
    emit(TripDetailLoading());
    try {
      final trip = await _tripRepository.getTrip(event.tripId);
      final itinerary = await _itineraryRepository.getItinerary(event.tripId);
      final expenses = await _expenseRepository.getExpenses(event.tripId);
      final polls = await _pollRepository.getPolls(event.tripId);

      // Convert typed lists to dynamic lists for state compatibility if needed
      // Or better, update state to use dynamic or specific types.
      // For now keep using the map structure returned by API where possible or toJson()
      emit(TripDetailLoaded(trip, List.from(itinerary),
          expenses: expenses.map((e) => e.toJson()).toList(),
          polls: polls.map((p) => p.toJson()).toList()));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  void _onReorderItinerary(
      ReorderItinerary event, Emitter<TripDetailState> emit) {
    if (state is TripDetailLoaded) {
      final currentState = state as TripDetailLoaded;
      final currentList = List<dynamic>.from(currentState.itinerary);
      final item = currentList.removeAt(event.oldIndex);
      // Adjust newIndex if removing from before it
      int newIndex = event.newIndex;
      if (event.oldIndex < newIndex) {
        newIndex -= 1;
      }
      currentList.insert(newIndex, item);
      emit(TripDetailLoaded(currentState.trip, currentList));
      // Note: Backend orders by start_time.
      // To persist reordering, we would need to update start_times or add an order field.
      // For now, this is a local UI update.
    }
  }

  Future<void> _onAddItineraryItem(
      AddItineraryItem event, Emitter<TripDetailState> emit) async {
    try {
      await _itineraryRepository.addItineraryItem(event.tripId, {
        'title': event.title,
        'description': event.description,
        'start_time': event.startTime.toIso8601String(),
      });
      // Reload details
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onDeleteItineraryItem(
      DeleteItineraryItem event, Emitter<TripDetailState> emit) async {
    try {
      await _itineraryRepository.deleteItineraryItem(event.itemId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onUpdateItineraryItem(
      UpdateItineraryItem event, Emitter<TripDetailState> emit) async {
    try {
      await _itineraryRepository.updateItineraryItem(event.itemId, event.data);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onAddExpense(
      AddExpenseEvent event, Emitter<TripDetailState> emit) async {
    try {
      await _expenseRepository
          .addExpense(event.expenseData..['trip'] = event.tripId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onDeleteExpense(
      DeleteExpenseEvent event, Emitter<TripDetailState> emit) async {
    try {
      await _expenseRepository.deleteExpense(event.expenseId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onCreatePoll(
      CreatePollEvent event, Emitter<TripDetailState> emit) async {
    try {
      await _pollRepository.createPoll(event.pollData..['trip'] = event.tripId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onDeletePoll(
      DeletePollEvent event, Emitter<TripDetailState> emit) async {
    try {
      await _pollRepository.deletePoll(event.pollId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }

  Future<void> _onVotePoll(
      VotePollEvent event, Emitter<TripDetailState> emit) async {
    try {
      await _pollRepository.votePoll(event.pollId, event.optionId);
      add(LoadTripDetail(event.tripId));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }
}
