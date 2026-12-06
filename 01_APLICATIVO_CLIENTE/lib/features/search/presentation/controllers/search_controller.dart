import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/exports.dart';

/// Parâmetros imutáveis da busca de viagens.
class SearchQueryState {
  const SearchQueryState({
    required this.originCity,
    required this.destinationCity,
    required this.travelDateKey,
    required this.passengersCount,
  });

  final String originCity;
  final String destinationCity;
  final String travelDateKey;
  final int passengersCount;

  SearchQueryState copyWith({
    String? originCity,
    String? destinationCity,
    String? travelDateKey,
    int? passengersCount,
  }) {
    return SearchQueryState(
      originCity: originCity ?? this.originCity,
      destinationCity: destinationCity ?? this.destinationCity,
      travelDateKey: travelDateKey ?? this.travelDateKey,
      passengersCount: passengersCount ?? this.passengersCount,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchQueryState &&
        other.originCity == originCity &&
        other.destinationCity == destinationCity &&
        other.travelDateKey == travelDateKey &&
        other.passengersCount == passengersCount;
  }

  @override
  int get hashCode =>
      Object.hash(originCity, destinationCity, travelDateKey, passengersCount);
}

/// Controlador do formulário de busca na tela inicial.
class SearchFormController extends Notifier<SearchQueryState> {
  @override
  SearchQueryState build() {
    final tomorrow =
        DateTime.now().toUtc().add(const Duration(days: 1));
    return SearchQueryState(
      originCity: 'Itaperuna',
      destinationCity: 'Rio de Janeiro',
      travelDateKey: getSaoPauloDateKey(tomorrow),
      passengersCount: 1,
    );
  }

  void setOrigin(String city) => state = state.copyWith(originCity: city);

  void setDestination(String city) =>
      state = state.copyWith(destinationCity: city);

  void swapCities() {
    state = state.copyWith(
      originCity: state.destinationCity,
      destinationCity: state.originCity,
    );
  }

  void setTravelDateKey(String dateKey) =>
      state = state.copyWith(travelDateKey: dateKey);

  void setPassengersCount(int count) =>
      state = state.copyWith(passengersCount: count.clamp(1, 5));
}

final searchFormProvider =
    NotifierProvider<SearchFormController, SearchQueryState>(
  SearchFormController.new,
);

/// Lista de cidades disponíveis carregada da camada de dados.
final availableCitiesProvider = FutureProvider<List<String>>((ref) async {
  final res = await ref.watch(bookingGatewayProvider).getCities();
  return switch (res) {
    Success<List<String>>(:final value) => value,
    FailureResult<List<String>>(:final failure) => throw failure,
  };
});

/// Consulta de viagens disponíveis para os filtros selecionados.
final tripSearchResultsProvider =
    FutureProvider.autoDispose.family<List<TripSummary>, SearchQueryState>(
  (ref, query) async {
    final res = await ref.watch(bookingGatewayProvider).searchTrips(
          originCity: query.originCity,
          destinationCity: query.destinationCity,
          travelDateKey: query.travelDateKey,
          passengersCount: query.passengersCount,
        );
    return switch (res) {
      Success<List<TripSummary>>(:final value) => value,
      FailureResult<List<TripSummary>>(:final failure) => throw failure,
    };
  },
);
