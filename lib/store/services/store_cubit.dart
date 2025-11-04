import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/store_service.dart';
import 'store_state.dart';

class StoreCubit extends Cubit<StoreState> {
  final StoreService _storeService;

  StoreCubit(this._storeService) : super(StoreInitial());

  Future<void> fetchStores() async {
    emit(StoreLoading());
    try {
      final stores = await _storeService.getStores();
      emit(StoreLoaded(stores));
    } catch (e) {
      emit(StoreError(e.toString()));
    }
  }

  Future<void> searchStores(String query) async {
    emit(StoreLoading()); // Mostramos el spinner mientras busca
    try {
      // Llamamos al mismo método del repositorio, pero ahora con el 'query'
      final stores = await _storeService.getStores(query: query);
      emit(StoreLoaded(stores));
    } catch (e) {
      emit(StoreError(e.toString()));
    }
  }
}
