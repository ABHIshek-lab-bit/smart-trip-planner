import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:smart_trip_planner/features/trips/data/trip_repository.dart';
import 'package:smart_trip_planner/features/trips/models/trip.dart';

// Events
abstract class TripsEvent extends Equatable {
  const TripsEvent();
  @override
  List<Object> get props => [];
}

class LoadTrips extends TripsEvent {}

class CreateTrip extends TripsEvent {
  final Trip trip;
  const CreateTrip(this.trip);
  @override
  List<Object> get props => [trip];
}

class DeleteTrip extends TripsEvent {
  final int tripId;
  const DeleteTrip(this.tripId);
  @override
  List<Object> get props => [tripId];
}

// States
abstract class TripsState extends Equatable {
  const TripsState();
  @override
  List<Object> get props => [];
}

class TripsInitial extends TripsState {}

class TripsLoading extends TripsState {}

class TripsLoaded extends TripsState {
  final List<Trip> trips;
  const TripsLoaded(this.trips);
  @override
  List<Object> get props => [trips];
}

class TripsError extends TripsState {
  final String message;
  const TripsError(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class TripsBloc extends Bloc<TripsEvent, TripsState> {
  final TripRepository _tripRepository;

  TripsBloc(this._tripRepository) : super(TripsInitial()) {
    on<LoadTrips>(_onLoadTrips);
    on<CreateTrip>(_onCreateTrip);
    on<DeleteTrip>(_onDeleteTrip);
  }

  Future<void> _onLoadTrips(LoadTrips event, Emitter<TripsState> emit) async {
    emit(TripsLoading());
    try {
      final trips = await _tripRepository.getTrips();
      emit(TripsLoaded(trips));
    } catch (e) {
      emit(TripsError(e.toString()));
    }
  }

  Future<void> _onCreateTrip(CreateTrip event, Emitter<TripsState> emit) async {
    try {
      emit(TripsLoading());
      await _tripRepository.createTrip(event.trip);
      add(LoadTrips());
    } catch (e) {
      emit(TripsError(e.toString()));
    }
  }

  Future<void> _onDeleteTrip(DeleteTrip event, Emitter<TripsState> emit) async {
    try {
      emit(TripsLoading());
      await _tripRepository.deleteTrip(event.tripId);
      add(LoadTrips());
    } catch (e) {
      emit(TripsError(e.toString()));
    }
  }
}
