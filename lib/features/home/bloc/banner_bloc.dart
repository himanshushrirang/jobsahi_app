import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/home_cache_service.dart';
import 'banner_event.dart';
import 'banner_state.dart';

class BannerBloc extends Bloc<BannerEvent, BannerState> {
  final ApiService _apiService = ApiService();
  final HomeCacheService _cacheService = HomeCacheService.instance;

  BannerBloc() : super(BannerInitial()) {
    on<LoadBannersEvent>(_onLoadBanners);
  }

  Future<void> _onLoadBanners(LoadBannersEvent event, Emitter<BannerState> emit) async {
    emit(BannerLoading());
    try {
      await _cacheService.initialize();
      
      // Try to load from cache first for immediate UI response
      final cachedBannerUrls = await _cacheService.getBannerImages();
      if (cachedBannerUrls != null && cachedBannerUrls.isNotEmpty) {
        // We only have URLs in cache currently, so we'll wrap them in the expected Map format
        final cachedBanners = cachedBannerUrls.map((url) => {
          'image_url': url,
          'title': '',
        }).toList();
        emit(BannerLoaded(cachedBanners));
      }

      // Fetch fresh data from API
      final banners = await _apiService.getActiveBanners();
      
      // Update cache
      final List<String> imageUrls = banners
          .map((b) => b['image_url'] as String)
          .toList();
      await _cacheService.storeBannerImages(imageUrls);

      emit(BannerLoaded(banners));
    } catch (e) {
      // If we already have cached data, don't show error to user
      if (state is! BannerLoaded) {
        emit(BannerError(e.toString()));
      }
    }
  }
}
