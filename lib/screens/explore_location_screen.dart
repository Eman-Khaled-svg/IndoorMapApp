import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Place {
  final String name;
  final String location;
  final double rating;
  final String walkTime;
  final String emoji;
  final bool isBusy;
  final List<String> directions;
  final LatLng latLng;

  Place(this.name, this.location, this.rating, this.walkTime, this.emoji, this.isBusy, this.directions, this.latLng);
}

class ExploreLocationScreen extends StatefulWidget {
  final String userName;
  
  const ExploreLocationScreen({super.key, required this.userName});

  @override
  _ExploreLocationScreenState createState() => _ExploreLocationScreenState();
}

class _ExploreLocationScreenState extends State<ExploreLocationScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String selectedDestination = '';
  bool isLoadingLocation = false;
  bool isNavigating = false;
  late GoogleMapController mapController;
  
  List<Place> nearbyPlaces = [
    Place(
      'مطعم الوجبات السريعة',
      'الطابق الأول',
      4.5,
      '2 دقيقة',
      '🍔',
      false,
      [
        'اخرج من المدخل الرئيسي.',
        'اتجه يمينًا.',
        'امش 50 مترًا حتى تصل إلى المطعم على يسارك.',
      ],
      const LatLng(30.0445, 31.2358),
    ),
    Place(
      'مكتبة الجامعة',
      'الطابق الثاني',
      4.8,
      '5 دقائق',
      '📚',
      true,
      [
        'اتجه إلى السلالم القريبة من المدخل الرئيسي.',
        'اصعد إلى الطابق الثاني.',
        'اتجه يسارًا وامش 100 متر.',
        'المكتبة ستكون على يمينك.',
      ],
      const LatLng(30.0446, 31.2356),
    ),
    Place(
      'كافيتيريا الطلاب',
      'الطابق الأرضي',
      4.2,
      '1 دقيقة',
      '☕',
      false,
      [
        'اخرج من المدخل الرئيسي.',
        'اتجه يسارًا.',
        'امش 20 مترًا، الكافيتيريا ستكون أمامك.',
      ],
      const LatLng(30.0443, 31.2359),
    ),
    Place(
      'قاعة المؤتمرات',
      'الطابق الثالث',
      4.6,
      '8 دقائق',
      '🎤',
      true,
      [
        'اتجه إلى المصعد القريب من المدخل الرئيسي.',
        'اصعد إلى الطابق الثالث.',
        'اخرج من المصعد واتجه يمينًا.',
        'امش 150 مترًا حتى تصل إلى قاعة المؤتمرات.',
      ],
      const LatLng(30.0447, 31.2355),
    ),
    Place(
      'صالة الرياضة',
      'الطابق السفلي',
      4.4,
      '10 دقائق',
      '🏋️',
      false,
      [
        'اتجه إلى السلالم القريبة من المدخل الرئيسي.',
        'انزل إلى الطابق السفلي.',
        'اتجه يسارًا وامش 200 متر.',
        'صالة الرياضة ستكون على يمينك.',
      ],
      const LatLng(30.0442, 31.2354),
    ),
    Place(
      'معمل الحاسوب',
      'الطابق الثاني',
      4.7,
      '6 دقائق',
      '💻',
      true,
      [
        'اتجه إلى المصعد القريب من المدخل الرئيسي.',
        'اصعد إلى الطابق الثاني.',
        'اخرج من المصعد واتجه يسارًا.',
        'امش 120 مترًا، المعمل سيكون على يمينك.',
      ],
      const LatLng(30.0448, 31.2353),
    ),
  ];

  Set<Marker> _createMarkers() {
    return nearbyPlaces.map((place) {
      return Marker(
        markerId: MarkerId(place.name),
        position: place.latLng,
        infoWindow: InfoWindow(
          title: place.name,
          snippet: '${place.location} - ${place.walkTime}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          place.isBusy ? BitmapDescriptor.hueRed : BitmapDescriptor.hueGreen,
        ),
        onTap: () {
          _navigateToPlace(place);
        },
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF87CEEB),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'اكتشف موقعك',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF87CEEB),
                      const Color(0xFF87CEEB).withOpacity(0.8),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCurrentLocationCard(),
                  const SizedBox(height: 20),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  _buildQuickStats(),
                  const SizedBox(height: 30),
                  _buildNearbyPlacesSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentLocationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.withOpacity(0.1),
            Colors.blue.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.location_on, color: Colors.white, size: 25),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'موقعك الحالي',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    Text(
                      'الطابق الأول - قرب المدخل الرئيسي',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoadingLocation)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    strokeWidth: 2,
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.green),
                  onPressed: () {
                    setState(() {
                      isLoadingLocation = true;
                    });
                    
                    Future.delayed(const Duration(seconds: 2), () {
                      setState(() {
                        isLoadingLocation = false;
                      });
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديث الموقع بنجاح! 📍'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: SizedBox(
                      height: 400,
                      child: GoogleMap(
                        initialCameraPosition: const CameraPosition(
                          target: LatLng(30.0444, 31.2357),
                          zoom: 18,
                        ),
                        markers: _createMarkers(),
                        onMapCreated: (GoogleMapController controller) {
                          mapController = controller;
                        },
                      ),
                    ),
                  );
                },
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF87CEEB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'عرض الخريطة',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'ابحث عن مكان... (مطعم، مكتبة، قاعة)',
          prefixIcon: const Icon(Icons.search, color: Color(0xFF87CEEB)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : const Icon(Icons.mic, color: Color(0xFF87CEEB)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        onChanged: (value) {
          setState(() {});
        },
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.traffic,
            title: 'حالة الزحمة',
            value: 'منخفضة',
            color: Colors.green,
            subtitle: '✨ الوقت مناسب للتنقل',
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildStatCard(
            icon: Icons.people,
            title: 'عدد الأشخاص',
            value: '23',
            color: Colors.orange,
            subtitle: 'في المنطقة الحالية',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyPlacesSection() {
    List<Place> filteredPlaces = nearbyPlaces.where((place) {
      return place.name.toLowerCase().contains(_searchController.text.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الأماكن القريبة منك',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF87CEEB),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('عرض المزيد من الأماكن قريباً!')),
                );
              },
              child: const Text(
                'عرض الكل',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 15),
        
        if (filteredPlaces.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                Icon(
                  Icons.search_off,
                  size: 60,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 15),
                Text(
                  'لم يتم العثور على أماكن',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'جرب البحث بكلمات أخرى',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredPlaces.length,
            itemBuilder: (context, index) {
              return _buildPlaceCard(filteredPlaces[index]);
            },
          ),
      ],
    );
  }

  Widget _buildPlaceCard(Place place) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: place.isBusy ? Colors.red.withOpacity(0.3) : Colors.green.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: place.isBusy ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                place.emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          
          const SizedBox(width: 15),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        place.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: place.isBusy ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        place.isBusy ? 'مزدحم' : 'متاح',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 5),
                
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      place.location,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      place.walkTime,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 5),
                
                Row(
                  children: [
                    Row(
                      children: List.generate(5, (starIndex) {
                        return Icon(
                          starIndex < place.rating.floor()
                              ? Icons.star
                              : starIndex < place.rating
                                  ? Icons.star_half
                                  : Icons.star_border,
                          size: 12,
                          color: Colors.amber,
                        );
                      }),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      place.rating.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 10),
          
          Column(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.directions,
                  color: Color(0xFF87CEEB),
                  size: 24,
                ),
                onPressed: () {
                  _navigateToPlace(place);
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.favorite_border,
                  color: Colors.grey[400],
                  size: 20,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تم إضافة ${place.name} للمفضلة! ❤️'),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToPlace(Place place) {
    setState(() {
      isNavigating = true;
      selectedDestination = place.name;
    });

    int currentStepIndex = 0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Row(
                children: [
                  const Icon(Icons.navigation, color: Color(0xFF87CEEB)),
                  const SizedBox(width: 10),
                  Text(
                    'التنقل إلى ${place.name}',
                    style: const TextStyle(color: Color(0xFF87CEEB)),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الوقت المقدر: ${place.walkTime}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.5, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      key: ValueKey<int>(currentStepIndex),
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF87CEEB).withOpacity(0.3)),
                      ),
                      child: Text(
                        'خطوة ${currentStepIndex + 1}: ${place.directions[currentStepIndex]}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (currentStepIndex + 1) / place.directions.length,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF87CEEB)),
                  ),
                ],
              ),
              actions: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.identity()..scale(currentStepIndex == place.directions.length - 1 ? 1.1 : 1.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentStepIndex == place.directions.length - 1 ? Colors.green : const Color(0xFF87CEEB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      setDialogState(() {
                        if (currentStepIndex < place.directions.length - 1) {
                          currentStepIndex++;
                        } else {
                          Navigator.of(dialogContext).pop();
                          setState(() {
                            isNavigating = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم بدء التنقل إلى ${place.name}! 🧭'),
                              backgroundColor: Colors.green,
                              action: SnackBarAction(
                                label: 'إيقاف',
                                textColor: Colors.white,
                                onPressed: () {
                                  setState(() {
                                    selectedDestination = '';
                                  });
                                },
                              ),
                            ),
                          );
                        }
                      });
                    },
                    child: Text(
                      currentStepIndex < place.directions.length - 1 ? 'تم' : 'إنهاء',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    setState(() {
                      isNavigating = false;
                    });
                  },
                  child: const Text('إلغاء', style: TextStyle(color: Colors.red)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}