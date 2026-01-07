import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/location_provider.dart';

/// Location Picker Widget for adding location to diary entries
class LocationPickerWidget extends ConsumerStatefulWidget {
  final Function(LocationData?)? onLocationChanged;
  final bool showInline;

  const LocationPickerWidget({
    super.key,
    this.onLocationChanged,
    this.showInline = false,
  });

  @override
  ConsumerState<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends ConsumerState<LocationPickerWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);
    final selectedLocation = ref.watch(selectedLocationProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.showInline) {
      return _buildInlineView(context, ref, locationState, selectedLocation);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Selected location display / picker button
        GestureDetector(
          onTap: () => _showLocationPicker(context, ref),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedLocation != null 
                    ? AppColors.primary.withOpacity(0.5)
                    : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selectedLocation != null ? Icons.location_on : Icons.add_location_outlined,
                  color: selectedLocation != null ? AppColors.primary : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: selectedLocation != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedLocation.displayName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (selectedLocation.address != null)
                              Text(
                                selectedLocation.address!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        )
                      : Text(
                          'Add Location',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
                if (selectedLocation != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      ref.read(locationProvider.notifier).clearSelectedLocation();
                      widget.onLocationChanged?.call(null);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else
                  Icon(
                    Icons.chevron_right,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInlineView(
    BuildContext context,
    WidgetRef ref,
    LocationState locationState,
    LocationData? selectedLocation,
  ) {
    final theme = Theme.of(context);

    if (selectedLocation != null) {
      return Chip(
        avatar: const Icon(Icons.location_on, size: 16, color: AppColors.primary),
        label: Text(
          selectedLocation.displayName,
          style: theme.textTheme.bodySmall,
        ),
        deleteIcon: const Icon(Icons.close, size: 14),
        onDeleted: () {
          ref.read(locationProvider.notifier).clearSelectedLocation();
          widget.onLocationChanged?.call(null);
        },
        backgroundColor: AppColors.primary.withOpacity(0.1),
      );
    }

    return IconButton(
      icon: const Icon(Icons.add_location_outlined),
      onPressed: () => _showLocationPicker(context, ref),
      tooltip: 'Add location',
    );
  }

  void _showLocationPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _LocationPickerSheet(
        onLocationSelected: (location) {
          ref.read(locationProvider.notifier).setSelectedLocation(location);
          widget.onLocationChanged?.call(location);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _LocationPickerSheet extends ConsumerStatefulWidget {
  final Function(LocationData) onLocationSelected;

  const _LocationPickerSheet({required this.onLocationSelected});

  @override
  ConsumerState<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<_LocationPickerSheet> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locationState = ref.watch(locationProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Add Location',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for a place...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _isSearching = value.isNotEmpty;
                });
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Current location button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _LocationOptionTile(
              icon: Icons.my_location,
              title: 'Use Current Location',
              subtitle: locationState.currentLocation?.displayName ?? 'Get your current location',
              color: AppColors.primary,
              isLoading: locationState.isLoading,
              onTap: () async {
                final notifier = ref.read(locationProvider.notifier);
                final location = await notifier.getCurrentLocation();
                if (location != null) {
                  widget.onLocationSelected(location);
                }
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Error message
          if (locationState.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        locationState.error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 8),
          
          // Section header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recent Locations',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Recent locations list
          Expanded(
            child: locationState.recentLocations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: 48,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No recent locations',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Use current location to get started',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: locationState.recentLocations.length,
                    itemBuilder: (context, index) {
                      final location = locationState.recentLocations[index];
                      return _RecentLocationTile(
                        location: location,
                        onTap: () => widget.onLocationSelected(location),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LocationOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _LocationOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  )
                : Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentLocationTile extends StatelessWidget {
  final LocationData location;
  final VoidCallback onTap;

  const _RecentLocationTile({
    required this.location,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.location_on_outlined,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      title: Text(
        location.displayName,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: location.address != null
          ? Text(
              location.address!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      ),
      onTap: onTap,
    );
  }
}

/// Compact location button for toolbar
class LocationToolbarButton extends ConsumerWidget {
  final VoidCallback? onTap;

  const LocationToolbarButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLocation = ref.watch(selectedLocationProvider);

    return IconButton(
      icon: Icon(
        selectedLocation != null ? Icons.location_on : Icons.add_location_outlined,
        color: selectedLocation != null ? AppColors.primary : null,
      ),
      onPressed: onTap,
      tooltip: selectedLocation != null ? selectedLocation.displayName : 'Add location',
    );
  }
}
