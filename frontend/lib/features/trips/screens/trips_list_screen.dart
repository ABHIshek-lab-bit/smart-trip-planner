import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smart_trip_planner/core/theme/app_theme.dart';
import 'package:smart_trip_planner/features/trips/bloc/trips_bloc.dart';
import 'package:smart_trip_planner/features/trips/models/trip.dart';

// Diverse travel images from Unsplash
final List<String> _tripImages = [
  'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800', // Paris
  'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800', // Mountains
  'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=800', // Beach sunset
  'https://images.unsplash.com/photo-1499856871940-a09627c6d7db?w=800', // Beach
  'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=800', // Desert
  'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=800', // Road trip
  'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=800', // City skyline
  'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800', // Tropical beach
  'https://images.unsplash.com/photo-1476900543704-4312b78632f8?w=800', // Forest
];

String _getImageForTrip(Trip trip) {
  final title = trip.title.toLowerCase();
  if (title.contains('paris')) {
    return 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800';
  } else if (title.contains('mountain') || title.contains('manali')) {
    return 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800';
  } else if (title.contains('beach') || title.contains('goa')) {
    return 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800';
  } else if (title.contains('agra') || title.contains('taj mahal')) {
    return 'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800';
  } else if (title.contains('rajasthan') || title.contains('jaipur')) {
    return 'https://images.unsplash.com/photo-1477587458883-47145ed94245?w=800';
  }
  // Safer random fallback that distributes across all images
  return _tripImages[trip.title.length % _tripImages.length];
}

class TripsListScreen extends StatefulWidget {
  const TripsListScreen({super.key});

  @override
  State<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends State<TripsListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TripsBloc>().add(LoadTrips());
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // For modern look
      body: BlocConsumer<TripsBloc, TripsState>(
        listener: (context, state) {
          if (state is TripsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Error: ${state.message}'),
                  backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is TripsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TripsLoaded) {
            final trips = state.trips;

            if (trips.isEmpty) {
              return _buildEmptyState();
            }

            // Prepare featured trips (take first 5)
            final featuredTrips = trips.take(5).toList();

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 80,
                  floating: false,
                  pinned: true,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                    title: Text(
                      'Discover',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        child: Text("Featured Trips",
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      const SizedBox(height: 10),
                      CarouselSlider(
                        options: CarouselOptions(
                          height: 380.0,
                          enlargeCenterPage: true,
                          autoPlay: true,
                          aspectRatio: 16 / 9,
                          autoPlayCurve: Curves.fastOutSlowIn,
                          enableInfiniteScroll: featuredTrips.length > 1,
                          autoPlayAnimationDuration:
                              const Duration(milliseconds: 800),
                          viewportFraction: 0.85,
                        ),
                        items: featuredTrips.map((trip) {
                          return Builder(
                            builder: (BuildContext context) {
                              return _HeroTripCard(
                                trip: trip,
                                imageUrl:
                                    trip.imageUrl ?? _getImageForTrip(trip),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        child: Text("All Adventures",
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final trip = trips[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _CompactTripCard(
                            trip: trip,
                            imageUrl: trip.imageUrl ?? _getImageForTrip(trip),
                          ),
                        );
                      },
                      childCount: trips.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            );
          }
          return Container();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-trip'),
        label: const Text("New Trip"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flight_takeoff, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text('No trips yet',
              style: TextStyle(color: Colors.grey[600], fontSize: 18)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.push('/create-trip'),
            icon: const Icon(Icons.add),
            label: const Text("Start an Adventure"),
          )
        ],
      ),
    );
  }
}

class _HeroTripCard extends StatelessWidget {
  final Trip trip;
  final String imageUrl;

  const _HeroTripCard({required this.trip, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/trips/${trip.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image with Fallback
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.network(
                    // Use diverse fallback if AI fails
                    _getImageForTrip(trip),
                    fit: BoxFit.cover,
                  );
                },
              ),
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.8),
                    ],
                    stops: const [0.5, 0.7, 1.0],
                  ),
                ),
              ),
              // Content
              // Glassmorphism Content Card
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.secondaryColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "${trip.startDate.day} ${monthName(trip.startDate.month)}",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.location_on,
                                      color: Colors.white70, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Explore",
                                    style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            trip.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month - 1];
  }
}

class _CompactTripCard extends StatelessWidget {
  final Trip trip;
  final String imageUrl;

  const _CompactTripCard({required this.trip, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    // Add simple entry animation logic or use a package if available.
    // Since we want "advanced" without new deps if possible, we can use a TweenAnimationBuilder
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16), // Moved margin here
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/trips/${trip.id}'),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                // FIX: Use Theme card color instead of hardcoded white
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                    child: Hero(
                      // Hero animation for image
                      tag: 'trip-img-${trip.id}',
                      child: Image.network(
                        imageUrl,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to Unsplash if AI image fails
                          return Image.network(
                            _getImageForTrip(trip),
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            trip.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            trip.description.isNotEmpty
                                ? trip.description
                                : "No description",
                            style: Theme.of(context).textTheme.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert,
                        color:
                            Theme.of(context).iconTheme.color), // Respect theme
                    onSelected: (value) {
                      if (value == 'delete') {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: Theme.of(context).cardTheme.color,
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
                                      .add(DeleteTrip(trip.id));
                                },
                                child: const Text('Delete',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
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
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
