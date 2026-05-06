import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../core/search/search_service.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/fixed_schedule.dart';

// Events
abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class InitializeSearch extends SearchEvent {
  final List<EventEntity> events;
  final List<FixedSchedule> schedules;

  const InitializeSearch({required this.events, required this.schedules});

  @override
  List<Object?> get props => [events, schedules];
}

class PerformSearch extends SearchEvent {
  final String query;

  const PerformSearch(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterByType extends SearchEvent {
  final String eventType;

  const FilterByType(this.eventType);

  @override
  List<Object?> get props => [eventType];
}

class ClearSearch extends SearchEvent {
  const ClearSearch();
}

// States
abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {
  const SearchInitial();
}

class SearchLoading extends SearchState {
  const SearchLoading();
}

class SearchResult extends SearchState {
  final List<EventEntity> events;
  final List<FixedSchedule> schedules;
  final String query;

  const SearchResult({
    required this.events,
    required this.schedules,
    this.query = '',
  });

  @override
  List<Object?> get props => [events, schedules, query];
}

class SearchEmpty extends SearchState {
  final String query;

  const SearchEmpty(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchService searchService;

  List<EventEntity> _allEvents = [];
  List<FixedSchedule> _allSchedules = [];

  SearchBloc({required this.searchService}) : super(const SearchInitial()) {
    on<InitializeSearch>(_onInitialize);
    on<PerformSearch>(_onPerformSearch);
    on<FilterByType>(_onFilterByType);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onInitialize(
    InitializeSearch event,
    Emitter<SearchState> emit,
  ) async {
    _allEvents = event.events;
    _allSchedules = event.schedules;
  }

  Future<void> _onPerformSearch(
    PerformSearch event,
    Emitter<SearchState> emit,
  ) async {
    emit(const SearchLoading());

    try {
      final result = await searchService.search(
        event.query,
        _allEvents,
        _allSchedules,
      );

      if (result.isEmpty) {
        emit(SearchEmpty(event.query));
      } else {
        emit(
          SearchResult(
            events: result.events,
            schedules: result.schedules,
            query: event.query,
          ),
        );
      }
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  Future<void> _onFilterByType(
    FilterByType event,
    Emitter<SearchState> emit,
  ) async {
    final filtered = searchService.filterByType(_allEvents, event.eventType);

    if (filtered.isEmpty) {
      emit(SearchEmpty(event.eventType));
    } else {
      emit(
        SearchResult(events: filtered, schedules: [], query: event.eventType),
      );
    }
  }

  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<SearchState> emit,
  ) async {
    emit(const SearchInitial());
  }
}
