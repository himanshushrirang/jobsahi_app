import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'home_event.dart';
import 'home_state.dart';
import '../../../core/utils/network_error_helper.dart';
import '../../jobs/bloc/jobs_bloc.dart';
import '../../jobs/bloc/jobs_event.dart' as jobs_events;
import '../../jobs/repositories/jobs_repository.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/home_cache_service.dart';

/// Home BLoC
/// Handles all home screen related business logic
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final JobsBloc _jobsBloc;
  final ApiService _apiService;
  final JobsRepository _jobsRepository;

  HomeBloc({
    JobsBloc? jobsBloc,
    ApiService? apiService,
    JobsRepository? jobsRepository,
  }) : _jobsBloc = jobsBloc ?? _createDefaultJobsBloc(),
       _apiService = apiService ?? ApiService(),
       _jobsRepository = jobsRepository ?? _createDefaultRepository(),
       super(const HomeInitial()) {
    // Register event handlers
    on<LoadHomeDataEvent>(_onLoadHomeData);
    on<ChangeTabEvent>(_onChangeTab);
    on<SearchJobsEvent>(_onSearchJobs);
    on<FilterJobsEvent>(_onFilterJobs);
    on<ToggleFiltersEvent>(_onToggleFilters);
    on<RefreshHomeDataEvent>(_onRefreshHomeData);
    on<ClearSearchEvent>(_onClearSearch);
    on<SaveJobEvent>(_onSaveJob);
    on<UnsaveJobEvent>(_onUnsaveJob);
    on<ApplyFilterEvent>(_onApplyFilter);
    on<ClearFilterEvent>(_onClearFilter);
    on<ClearAllFiltersEvent>(_onClearAllFilters);
    on<LoadPageEvent>(_onLoadPage);
  }

  /// Create default JobsBloc instance
  static JobsBloc _createDefaultJobsBloc() {
    // This will be injected via dependency injection
    throw UnimplementedError(
      'JobsBloc must be provided via dependency injection',
    );
  }

  /// Create default JobsRepository instance
  static JobsRepository _createDefaultRepository() {
    // This will be injected via dependency injection
    throw UnimplementedError(
      'JobsRepository must be provided via dependency injection',
    );
  }

  /// Handle load home data
  Future<void> _onLoadHomeData(
    LoadHomeDataEvent event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(const HomeLoading());

      // Try to load from cache first for offline support
      final cacheService = HomeCacheService.instance;
      await cacheService.initialize();

      List<Map<String, dynamic>> featuredJobs = [];
      List<Map<String, dynamic>> allJobs = [];
      List<String> savedJobIds = [];
      bool loadedFromCache = false;
      int currentPage = 1;
      int totalPages = 1;
      int totalCount = 0;

      // Load from cache if available
      final cachedData = await cacheService.getHomeData();
      if (cachedData != null && await cacheService.isCacheValid()) {
        try {
          allJobs = List<Map<String, dynamic>>.from(
            cachedData['allJobs'] ?? [],
          );
          featuredJobs = List<Map<String, dynamic>>.from(
            cachedData['featuredJobs'] ?? [],
          );
          savedJobIds = List<String>.from(cachedData['savedJobIds'] ?? []);
          loadedFromCache = true;
          debugPrint('🔵 [Home] Loaded data from cache');

          // Emit cached data immediately for offline support
          final sortedJobs = _sortJobsByFeaturedAndRecent(
            allJobs,
            featuredJobs,
          );
          emit(
            HomeLoaded(
              recommendedJobs: sortedJobs,
              filteredJobs: sortedJobs,
              featuredJobs: featuredJobs,
              savedJobIds: savedJobIds.toSet(),
              allJobs: sortedJobs,
              currentPage: currentPage,
              totalPages: totalPages,
              totalCount: allJobs.length,
            ),
          );
        } catch (e) {
          debugPrint('🔴 [Home] Error loading from cache: $e');
        }
      }

      // Try to load from API (will update cache if successful)
      try {
        final featuredResponse = await _apiService.getFeaturedJobs();
        featuredJobs = featuredResponse.data;
        debugPrint(
          '🔵 [Home] Loaded ${featuredJobs.length} featured jobs from API',
        );
      } catch (e) {
        debugPrint('🔴 [Home] Failed to load featured jobs from API: $e');
        // If no cache, continue with empty list
        if (!loadedFromCache) {
          featuredJobs = [];
        }
      }

      // Load jobs with pagination (default page 1)
      final jobsResponse = await _jobsRepository.getJobs(
        page: currentPage,
        limit: 10,
      );

      if (jobsResponse.status) {
        allJobs = jobsResponse.data.map((job) => _jobToMap(job)).toList();
        
        // Extract pagination info
        final paginationData = jobsResponse.pagination;
        if (paginationData != null) {
          currentPage = paginationData['current_page'] as int? ?? 1;
          totalPages = paginationData['total_pages'] as int? ?? 1;
          totalCount = paginationData['total_count'] as int? ?? allJobs.length;
        } else {
          totalCount = jobsResponse.totalCount ?? allJobs.length;
        }

        // Load saved jobs
        try {
          final savedJobsResponse = await _jobsRepository.getSavedJobs();
          if (savedJobsResponse.status) {
            savedJobIds = savedJobsResponse.data
                .map((item) => item.jobId.toString())
                .toList();
          }
        } catch (e) {
          debugPrint('🔴 [Home] Failed to load saved jobs: $e');
        }

        // Sort jobs: Featured jobs first (by recent), then non-featured jobs (by recent)
        final sortedJobs = _sortJobsByFeaturedAndRecent(
          allJobs,
          featuredJobs,
        );

        final recommendedJobs = sortedJobs;
        final filteredJobs = sortedJobs;
        
        // Initialize cache with page 1
        final initialCache = <int, List<Map<String, dynamic>>>{1: sortedJobs};

        // Store in cache for offline use
        try {
          await cacheService.storeHomeData(
            allJobs: allJobs,
            featuredJobs: featuredJobs,
            savedJobIds: savedJobIds,
          );
          debugPrint('🔵 [Home] Stored data in cache');
        } catch (e) {
          debugPrint('🔴 [Home] Failed to store in cache: $e');
        }

        emit(
          HomeLoaded(
            recommendedJobs: recommendedJobs,
            filteredJobs: filteredJobs,
            featuredJobs: featuredJobs,
            savedJobIds: savedJobIds.toSet(),
            allJobs: sortedJobs,
            currentPage: currentPage,
            totalPages: totalPages,
            totalCount: totalCount,
            previousPage: 1,
            cachedPages: initialCache,
          ),
        );
      }
    } catch (e) {
      // Try to load from cache as fallback
      try {
        final cacheService = HomeCacheService.instance;
        await cacheService.initialize();
        final cachedData = await cacheService.getHomeData();
        if (cachedData != null) {
          final allJobs = List<Map<String, dynamic>>.from(
            cachedData['allJobs'] ?? [],
          );
          final featuredJobs = List<Map<String, dynamic>>.from(
            cachedData['featuredJobs'] ?? [],
          );
          final savedJobIds = List<String>.from(
            cachedData['savedJobIds'] ?? [],
          );

            final sortedJobs = _sortJobsByFeaturedAndRecent(
              allJobs,
              featuredJobs,
            );
            
            final hasInternet = await NetworkErrorHelper.checkInternetConnectivity();
            
            emit(
              HomeLoaded(
                recommendedJobs: sortedJobs,
                filteredJobs: sortedJobs,
                featuredJobs: featuredJobs,
                savedJobIds: savedJobIds.toSet(),
                allJobs: sortedJobs,
                currentPage: 1,
                totalPages: 1,
                totalCount: allJobs.length,
                isOffline: !hasInternet,
                errorMessage: NetworkErrorHelper.extractErrorMessage(e),
              ),
            );
            return;
          }
      } catch (cacheError) {
        debugPrint('🔴 [Home] Cache fallback also failed: $cacheError');
      }

      _handleHomeError(e, emit, defaultMessage: 'Failed to load home data');
    }
  }

  // Helper method to convert Job to Map
  Map<String, dynamic> _jobToMap(dynamic job) {
    // If job is already a map, return it
    if (job is Map<String, dynamic>) {
      return job;
    }
    // If job has a toJson method, use it and enhance with additional fields
    if (job is Object) {
      try {
        final jobJson = (job as dynamic).toJson() as Map<String, dynamic>;
        
        // Add formatted salary field for UI
        final salaryMin = double.tryParse(jobJson['salary_min']?.toString() ?? '0') ?? 0;
        final salaryMax = double.tryParse(jobJson['salary_max']?.toString() ?? '0') ?? 0;
        
        String formattedSalary;
        if (salaryMin == 0 && salaryMax == 0) {
          formattedSalary = 'Salary not specified';
        } else if (salaryMin == 0) {
          formattedSalary = 'Up to ₹${_formatSalaryValue(salaryMax)}';
        } else if (salaryMax == 0) {
          formattedSalary = '₹${_formatSalaryValue(salaryMin)}+';
        } else if (salaryMin == salaryMax) {
          formattedSalary = '₹${_formatSalaryValue(salaryMin)}';
        } else {
          formattedSalary = '₹${_formatSalaryValue(salaryMin)} - ₹${_formatSalaryValue(salaryMax)}';
        }
        
        // Add salary field
        jobJson['salary'] = formattedSalary;
        
        // Add company field (alias for company_name)
        jobJson['company'] = jobJson['company_name'] ?? '';
        
        // Add job_type_display field
        final jobType = jobJson['job_type']?.toString() ?? '';
        jobJson['job_type_display'] = _getJobTypeDisplay(jobType);
        
        // Convert is_remote to bool (handle both int and bool)
        final isRemoteValue = jobJson['is_remote'];
        if (isRemoteValue is int) {
          jobJson['is_remote'] = isRemoteValue == 1;
        } else if (isRemoteValue is bool) {
          jobJson['is_remote'] = isRemoteValue;
        } else {
          jobJson['is_remote'] = false;
        }
        
        // Ensure is_saved and is_applied are present as int
        jobJson['is_saved'] = (jobJson['is_saved'] as int?) ?? 0;
        jobJson['is_applied'] = (jobJson['is_applied'] as int?) ?? 0;
        
        return jobJson;
      } catch (e) {
        debugPrint('🔴 [Home] Error converting job to map: $e');
        return {};
      }
    }
    return {};
  }

  // Helper to format salary values
  String _formatSalaryValue(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  // Helper to get job type display text
  String _getJobTypeDisplay(String jobType) {
    switch (jobType.toLowerCase()) {
      case 'full_time':
        return 'Full-Time';
      case 'part_time':
        return 'Part-Time';
      case 'contract':
        return 'Contract';
      case 'internship':
        return 'Internship';
      default:
        return 'Full-Time';
    }
  }

  /// Handle tab change
  void _onChangeTab(ChangeTabEvent event, Emitter<HomeState> emit) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      emit(currentState.copyWith(selectedTabIndex: event.tabIndex));
    }
  }

  /// Handle search jobs
  Future<void> _onSearchJobs(
    SearchJobsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;

      // Reload data from server with search keyword
      try {
        await _loadJobsWithFilters(
          emit: emit,
          currentState: currentState.copyWith(searchQuery: event.query),
          activeFilters: currentState.activeFilters,
          page: 1, // Reset to page 1 when searching
        );
      } catch (e) {
        debugPrint('🔴 [Home] Error searching jobs: $e');
        emit(currentState.copyWith(searchQuery: event.query));
      }
    }
  }

  /// Handle refresh home data
  Future<void> _onRefreshHomeData(
    RefreshHomeDataEvent event,
    Emitter<HomeState> emit,
  ) async {
    // Reload home data
    add(const LoadHomeDataEvent());
  }

  /// Handle clear search
  void _onClearSearch(ClearSearchEvent event, Emitter<HomeState> emit) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      // recommendedJobs is already sorted, so just use it directly
      emit(
        currentState.copyWith(
          searchQuery: '',
          filteredJobs: currentState.recommendedJobs,
        ),
      );
    }
  }

  /// Handle filter jobs
  Future<void> _onFilterJobs(
    FilterJobsEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;
    final filteredJobs = _filterJobs(
      currentState.recommendedJobs,
      event.category,
    );

    emit(
      currentState.copyWith(
        filteredJobs: filteredJobs,
        selectedCategory: event.category,
      ),
    );
  }

  /// Handle toggle filters
  Future<void> _onToggleFilters(
    ToggleFiltersEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;
    final newShowFilters = !currentState.showFilters;

    emit(
      currentState.copyWith(
        showFilters: newShowFilters,
        selectedCategory: newShowFilters
            ? currentState.selectedCategory
            : 'All',
        filteredJobs: newShowFilters
            ? currentState.filteredJobs
            : currentState.recommendedJobs,
      ),
    );
  }

  /// Handle save job
  Future<void> _onSaveJob(SaveJobEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;

    try {
      debugPrint('🔵 [HomeBloc] Saving job with ID: ${event.jobId}');

      // Call JobsBloc to save job via API
      _jobsBloc.add(jobs_events.SaveJobEvent(jobId: event.jobId));

      // Update local state immediately for better UX
      final newSavedJobIds = Set<String>.from(currentState.savedJobIds);
      newSavedJobIds.add(event.jobId);

      emit(currentState.copyWith(savedJobIds: newSavedJobIds));

      debugPrint('✅ [HomeBloc] Job save event dispatched to JobsBloc');
    } catch (e) {
      debugPrint('🔴 [HomeBloc] Error saving job: $e');
      // Revert state if error occurs
      emit(currentState);
    }
  }

  /// Handle unsave job
  Future<void> _onUnsaveJob(
    UnsaveJobEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;

    try {
      debugPrint('🔵 [HomeBloc] Unsaving job with ID: ${event.jobId}');

      // Call JobsBloc to unsave job (if API supports it, otherwise just update local state)
      _jobsBloc.add(jobs_events.UnsaveJobEvent(jobId: event.jobId));

      // Update local state immediately
      final newSavedJobIds = Set<String>.from(currentState.savedJobIds);
      newSavedJobIds.remove(event.jobId);

      emit(currentState.copyWith(savedJobIds: newSavedJobIds));

      debugPrint('✅ [HomeBloc] Job unsave event dispatched');
    } catch (e) {
      debugPrint('🔴 [HomeBloc] Error unsaving job: $e');
      // Revert state if error occurs
      emit(currentState);
    }
  }

  /// Handle apply filter
  void _onApplyFilter(ApplyFilterEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;

    // Update active filters
    final newFilters = Map<String, String?>.from(currentState.activeFilters);
    
    // If clicking the same filter again with same value, clear it
    final currentValue = currentState.activeFilters[event.filterType];
    if (currentValue == event.filterValue) {
      newFilters.remove(event.filterType);
    } else {
      newFilters[event.filterType] = event.filterValue;
    }

    // Emit loading state briefly
    emit(currentState.copyWith(activeFilters: newFilters));

    // Reload data from server with filters
    try {
      await _loadJobsWithFilters(
        emit: emit,
        currentState: currentState,
        activeFilters: newFilters,
        page: 1, // Reset to page 1 when applying new filter
      );
    } catch (e) {
      debugPrint('🔴 [Home] Error applying filter: $e');
      emit(currentState.copyWith(activeFilters: newFilters));
    }
  }

  /// Handle load page
  Future<void> _onLoadPage(LoadPageEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;
    final prevPage = currentState.currentPage;

    try {
      // Check if page is already cached
      if (currentState.cachedPages.containsKey(event.page)) {
        debugPrint('✅ [Home] Page ${event.page} loaded from cache');
        final cachedJobs = currentState.cachedPages[event.page]!;
        
        emit(currentState.copyWith(
          recommendedJobs: cachedJobs,
          filteredJobs: cachedJobs,
          previousPage: prevPage,
          currentPage: event.page,
          loadingPage: null,
        ));
        return;
      }

      // Not cached - set loading page and fetch
      debugPrint('🔵 [Home] Fetching page ${event.page} from API');
      emit(currentState.copyWith(loadingPage: event.page));

      await _loadJobsWithFilters(
        emit: emit,
        currentState: currentState,
        activeFilters: currentState.activeFilters,
        page: event.page,
        previousPage: prevPage,
      );
    } catch (e) {
      debugPrint('🔴 [Home] Error loading page: $e');
      emit(currentState.copyWith(loadingPage: null));
    }
  }

  /// Load jobs with filters from server
  Future<void> _loadJobsWithFilters({
    required Emitter<HomeState> emit,
    required HomeLoaded currentState,
    required Map<String, String?> activeFilters,
    required int page,
    int? previousPage,
  }) async {
    try {
      // Convert filter values to API format
      String? salary;
      String? location;
      String? jobType;
      String? workMode;

      for (final entry in activeFilters.entries) {
        switch (entry.key) {
          case 'salary':
            // Convert salary range to API format
            switch (entry.value) {
              case '₹0 - ₹10K':
                salary = '0-10000';
                break;
              case '₹10K - ₹15K':
                salary = '10000-15000';
                break;
              case '₹15K - ₹20K':
                salary = '15000-20000';
                break;
              case '₹20K - ₹30K':
                salary = '20000-30000';
                break;
              case 'Above ₹30K':
                salary = '30000+';
                break;
            }
            break;
          case 'location':
            location = entry.value;
            break;
          case 'job_type':
            jobType = entry.value;
            break;
          case 'work_mode':
            workMode = entry.value?.toLowerCase();
            break;
        }
      }

      // Fetch jobs with filters from API
      final jobsResponse = await _jobsRepository.getJobs(
        page: page,
        limit: 10,
        keyword: currentState.searchQuery.isNotEmpty ? currentState.searchQuery : null,
        location: location,
        jobType: jobType,
        salary: salary,
        workMode: workMode,
      );

      if (jobsResponse.status) {
        final allJobs = jobsResponse.data.map((job) => _jobToMap(job)).toList();
        
        // Extract pagination info
        int currentPage = page;
        int totalPages = 1;
        int totalCount = allJobs.length;
        
        final paginationData = jobsResponse.pagination;
        if (paginationData != null) {
          currentPage = paginationData['current_page'] as int? ?? page;
          totalPages = paginationData['total_pages'] as int? ?? 1;
          totalCount = paginationData['total_count'] as int? ?? allJobs.length;
        } else {
          totalCount = jobsResponse.totalCount ?? allJobs.length;
        }

        // Sort jobs
        final sortedJobs = _sortJobsByFeaturedAndRecent(
          allJobs,
          currentState.featuredJobs,
        );
        
        // Update cache with new page
        final updatedCache = Map<int, List<Map<String, dynamic>>>.from(currentState.cachedPages);
        updatedCache[page] = sortedJobs;

        emit(
          currentState.copyWith(
            recommendedJobs: sortedJobs,
            filteredJobs: sortedJobs,
            allJobs: sortedJobs,
            activeFilters: activeFilters,
            currentPage: currentPage,
            totalPages: totalPages,
            totalCount: totalCount,
            previousPage: previousPage ?? currentState.previousPage,
            cachedPages: updatedCache,
            loadingPage: null,
          ),
        );
      } else {
        emit(currentState.copyWith(loadingPage: null));
      }
    } catch (e) {
      debugPrint('🔴 [Home] Error loading jobs with filters: $e');
      emit(currentState.copyWith(loadingPage: null));
      rethrow;
    }
  }

  /// Handle clear specific filter
  void _onClearFilter(ClearFilterEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;
    final newFilters = Map<String, String?>.from(currentState.activeFilters);
    newFilters.remove(event.filterType);

    // Reload data from server with updated filters
    try {
      await _loadJobsWithFilters(
        emit: emit,
        currentState: currentState,
        activeFilters: newFilters,
        page: 1, // Reset to page 1 when clearing filter
      );
    } catch (e) {
      debugPrint('🔴 [Home] Error clearing filter: $e');
      emit(currentState.copyWith(activeFilters: newFilters));
    }
  }

  /// Handle clear all filters
  void _onClearAllFilters(ClearAllFiltersEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;

    // Reload data from server without filters
    try {
      await _loadJobsWithFilters(
        emit: emit,
        currentState: currentState,
        activeFilters: {},
        page: 1, // Reset to page 1 when clearing all filters
      );
    } catch (e) {
      debugPrint('🔴 [Home] Error clearing all filters: $e');
      emit(currentState.copyWith(activeFilters: {}));
    }
  }

  /// Apply multiple filters to jobs list in combination
  List<Map<String, dynamic>> _applyMultipleFilters(
    List<Map<String, dynamic>> jobs,
    Map<String, String?> filters,
  ) {
    if (filters.isEmpty) {
      return jobs;
    }

    var filteredJobs = jobs;

    for (final entry in filters.entries) {
      final filterType = entry.key;
      final filterValue = entry.value;

      if (filterValue == null || filterValue.isEmpty) {
        continue;
      }

      filteredJobs = _applyFilter(filteredJobs, filterType, filterValue);
    }

    return filteredJobs;
  }

  /// Apply filter to jobs list
  List<Map<String, dynamic>> _applyFilter(
    List<Map<String, dynamic>> jobs,
    String filterType,
    String? filterValue,
  ) {
    if (filterValue == null || filterValue.isEmpty) {
      return jobs;
    }

    switch (filterType) {
      case 'fields':
        return jobs.where((job) {
          final title = job['title']?.toString().toLowerCase() ?? '';
          final description =
              job['description']?.toString().toLowerCase() ?? '';
          final filterLower = filterValue.toLowerCase();
          return title.contains(filterLower) ||
              description.contains(filterLower);
        }).toList();

      case 'salary':
        // Apply range-based filtering using salary RANGE overlap,
        // to match the salary filter options shown on the Home screen.
        return jobs.where((job) {
          final salaryText = job['salary']?.toString() ?? '';
          final range = _parseSalaryRangeToInt(salaryText);
          if (range == null) return false;

          final minSalary = range['min']!;
          final maxSalary = range['max']!;

          switch (filterValue) {
            case '₹0 - ₹10K':
              return _salaryOverlaps(minSalary, maxSalary, 0, 10000);
            case '₹10K - ₹15K':
              return _salaryOverlaps(minSalary, maxSalary, 10000, 15000);
            case '₹15K - ₹20K':
              return _salaryOverlaps(minSalary, maxSalary, 15000, 20000);
            case '₹20K - ₹30K':
              return _salaryOverlaps(minSalary, maxSalary, 20000, 30000);
            case 'Above ₹30K':
              return _salaryOverlaps(minSalary, maxSalary, 30000, null);
            default:
              // Fallback to substring match if an unknown value appears
              final filterLower = filterValue.toLowerCase();
              return salaryText.toLowerCase().contains(filterLower);
          }
        }).toList();

      case 'location':
        return jobs.where((job) {
          final location = job['location']?.toString().toLowerCase() ?? '';
          final filterLower = filterValue.toLowerCase();
          return location.contains(filterLower);
        }).toList();

      case 'job_type':
        return jobs.where((job) {
          final jobType =
              job['job_type_display']?.toString() ??
              job['job_type']?.toString() ??
              '';
          final normalizedType = jobType.toLowerCase();
          final filterLower = filterValue.toLowerCase();

          if (filterLower == 'full-time') {
            return normalizedType.contains('full');
          } else if (filterLower == 'part-time') {
            return normalizedType.contains('part');
          } else if (filterLower == 'internship') {
            return normalizedType.contains('intern');
          }
          return false;
        }).toList();

      case 'work_mode':
        return jobs.where((job) {
          final isRemote = job['is_remote'] ?? false;
          final filterLower = filterValue.toLowerCase();

          if (filterLower == 'remote') {
            return isRemote;
          } else if (filterLower == 'on-site') {
            return !isRemote;
          }
          return false;
        }).toList();

      default:
        return jobs;
    }
  }

  /// Filter jobs by category
  List<Map<String, dynamic>> _filterJobs(
    List<Map<String, dynamic>> jobs,
    String category,
  ) {
    if (category == 'All') {
      return jobs;
    }

    return jobs.where((job) {
      final jobCategory = job['category']?.toString().toLowerCase() ?? '';
      return jobCategory.contains(category.toLowerCase());
    }).toList();
  }

  /// Parse salary string into a [min, max] range (in rupees per month).
  /// Works with formats like:
  /// - '₹16.0K - ₹22.0K'
  /// - '₹14K-20K'
  /// - '₹2.5 LPA'
  Map<String, int>? _parseSalaryRangeToInt(String salaryText) {
    if (salaryText.isEmpty) return null;

    final regex = RegExp(r'([\d]+(?:\.\d+)?)');
    final matches = regex.allMatches(salaryText).toList();
    if (matches.isEmpty) return null;

    // If only one number, treat it as both min and max
    final firstStr = matches.first.group(1);
    final lastStr = matches.last.group(1);
    if (firstStr == null || lastStr == null) return null;

    final firstVal = double.tryParse(firstStr);
    final lastVal = double.tryParse(lastStr);
    if (firstVal == null || lastVal == null) return null;

    final lower = salaryText.toLowerCase();

    int toRupees(double v) {
      if (lower.contains('lpa') ||
          lower.contains('lac') ||
          lower.contains('lakh')) {
        // Lakhs per annum -> approx per month
        return (v * 100000 / 12).round();
      } else if (lower.contains('k')) {
        // Thousands per month
        return (v * 1000).round();
      } else {
        return v.round();
      }
    }

    final min = toRupees(firstVal);
    final max = toRupees(lastVal);

    return {
      'min': min <= max ? min : max,
      'max': max >= min ? max : min,
    };
  }

  /// Check if job salary range [jobMin, jobMax] overlaps filter range [filterMin, filterMax].
  /// If filterMax is null, treat it as "no upper limit".
  bool _salaryOverlaps(int jobMin, int jobMax, int filterMin, int? filterMax) {
    final effectiveFilterMax = filterMax ?? 1 << 31; // large number as infinity
    return jobMax >= filterMin && jobMin <= effectiveFilterMax;
  }

  /// Sort jobs: Featured jobs first (sorted by recent), then non-featured jobs (sorted by recent), closed jobs at the end
  List<Map<String, dynamic>> _sortJobsByFeaturedAndRecent(
    List<Map<String, dynamic>> jobs,
    List<Map<String, dynamic>> featuredJobs,
  ) {
    // Create a set of featured job IDs for quick lookup
    final featuredJobIds = featuredJobs.map((featuredJob) {
      final id = featuredJob['id'];
      return id is int ? id.toString() : id?.toString() ?? '';
    }).toSet();

    // Separate jobs into: featured open, featured closed, non-featured open, non-featured closed
    final List<Map<String, dynamic>> featuredOpenJobs = [];
    final List<Map<String, dynamic>> featuredClosedJobs = [];
    final List<Map<String, dynamic>> nonFeaturedOpenJobs = [];
    final List<Map<String, dynamic>> nonFeaturedClosedJobs = [];

    for (final job in jobs) {
      final jobId = job['id'] is int
          ? job['id'].toString()
          : job['id']?.toString() ?? '';

      final isFeatured = featuredJobIds.contains(jobId);
      final isClosed = _isJobClosed(job);

      if (isFeatured) {
        if (isClosed) {
          featuredClosedJobs.add(job);
        } else {
          featuredOpenJobs.add(job);
        }
      } else {
        if (isClosed) {
          nonFeaturedClosedJobs.add(job);
        } else {
          nonFeaturedOpenJobs.add(job);
        }
      }
    }

    // Sort all lists by created_at (most recent first)
    final sortedFeaturedOpen = _sortJobsByDate(featuredOpenJobs);
    final sortedFeaturedClosed = _sortJobsByDate(featuredClosedJobs);
    final sortedNonFeaturedOpen = _sortJobsByDate(nonFeaturedOpenJobs);
    final sortedNonFeaturedClosed = _sortJobsByDate(nonFeaturedClosedJobs);

    // Combine: featured open first, then non-featured open, then featured closed, then non-featured closed
    return [
      ...sortedFeaturedOpen,
      ...sortedNonFeaturedOpen,
      ...sortedFeaturedClosed,
      ...sortedNonFeaturedClosed,
    ];
  }

  /// Check if a job is closed
  bool _isJobClosed(Map<String, dynamic> job) {
    // Check status
    final jobStatus = job['status']?.toString().toLowerCase() ?? '';
    final isStatusClosed = jobStatus == 'closed' || jobStatus == 'expired';

    // Check if deadline has passed
    bool isDeadlinePassed = false;
    final deadline = job['application_deadline'];
    if (deadline != null) {
      try {
        final deadlineDate = DateTime.parse(deadline.toString());
        final now = DateTime.now();
        isDeadlinePassed = deadlineDate.difference(now).isNegative;
      } catch (e) {
        // If parsing fails, assume deadline is not passed
        isDeadlinePassed = false;
      }
    }

    return isStatusClosed || isDeadlinePassed;
  }

  /// Sort jobs by created_at date (most recent first)
  List<Map<String, dynamic>> _sortJobsByDate(List<Map<String, dynamic>> jobs) {
    return List<Map<String, dynamic>>.from(jobs)..sort((a, b) {
      final dateA = _parseDate(a['created_at']);
      final dateB = _parseDate(b['created_at']);

      // Most recent first (descending order)
      return dateB.compareTo(dateA);
    });
  }

  /// Parse date string to DateTime
  DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) {
      return DateTime(1970); // Very old date for null values
    }

    try {
      if (dateValue is String) {
        return DateTime.parse(dateValue);
      } else if (dateValue is DateTime) {
        return dateValue;
      }
    } catch (e) {
      debugPrint('🔴 [Home] Error parsing date: $dateValue, error: $e');
    }

    return DateTime(1970); // Very old date for invalid values
  }

  /// Helper method to handle errors and emit appropriate error state
  /// Detects network errors and formats messages accordingly
  void _handleHomeError(
    dynamic error,
    Emitter<HomeState> emit, {
    String? defaultMessage,
  }) {
    final errorMessage = NetworkErrorHelper.isNetworkError(error)
        ? NetworkErrorHelper.getNetworkErrorMessage(error)
        : NetworkErrorHelper.extractErrorMessage(
            error,
            defaultMessage: defaultMessage,
          );

    emit(HomeError(message: errorMessage));
  }
}
