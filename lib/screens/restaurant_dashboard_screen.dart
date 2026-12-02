import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/food_data.dart';
import '../data/order_manager.dart';
import '../data/kds_manager.dart';
import 'login_screen.dart';
import 'restaurant_notifications_screen.dart';
import 'restaurant_settings_screen.dart';
import 'merchant_kds_screen.dart';
import '../widgets/restaurant/restaurant_header_card.dart';
import '../widgets/restaurant/restaurant_incoming_tab.dart';
import '../widgets/restaurant/restaurant_preparing_tab.dart';
import '../widgets/restaurant/restaurant_ready_tab.dart';
import '../widgets/restaurant/restaurant_menu_stock_tab.dart';
import '../widgets/restaurant/restaurant_messages_tab.dart';
import '../widgets/restaurant/restaurant_profile_tab.dart';
import '../widgets/restaurant/restaurant_edit_profile_modal.dart';
import '../widgets/restaurant/restaurant_business_id_modal.dart';
import '../widgets/restaurant/food_photo_proof_modal.dart';

class RestaurantDashboardScreen extends StatefulWidget {
  final String merchantEmail;

  const RestaurantDashboardScreen({
    super.key,
    this.merchantEmail = 'resto@gocravestaff.ph',
  });

  @override
  State<RestaurantDashboardScreen> createState() {
    return _RestaurantDashboardScreenState();
  }
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  int _selectedTab = 0;
  bool _isAcceptingOrders = true;
  final Color brandColor = const Color(0xFFFF5622);

  String _storeName = 'GoCrave Central Kitchen';
  String _storePhone = '0917 888 9900';
  String _branchAddress = 'McArthur Highway, Malolos City, Bulacan';
  String _operatingHours = '8:00 AM - 10:00 PM (Mon - Sun)';
  String _storeAvatarUrl = 'https://images.unsplash.com/photo-1577219491135-ce391730fb2c?q=80&w=200&auto=format&fit=crop';

  final List<String> _storeAvatars = [
    'https://images.unsplash.com/photo-1577219491135-ce391730fb2c?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1583394293214-28ded15ee548?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1552566626-52f8b828add9?q=80&w=200&auto=format&fit=crop',
    'https://api.dicebear.com/7.x/adventurer/png?seed=ChefMarco&scale=120',
    'https://api.dicebear.com/7.x/adventurer/png?seed=StaffElena&scale=120',
    'https://api.dicebear.com/7.x/adventurer/png?seed=BakerLeo&scale=120',
  ];

  final Map<String, bool> _merchantStockStatus = {
    for (var item in allFoodItems) item['title']!: true,
  };

  final List<Map<String, dynamic>> _incomingOrders = [];
  final List<Map<String, dynamic>> _preparingOrders = [];
  final List<Map<String, dynamic>> _readyOrders = [];

  @override
  void initState() {
    super.initState();
    OrderManager().addListener(_updateState);
    KdsManager().addListener(_updateState);
  }

  @override
  void dispose() {
    OrderManager().removeListener(_updateState);
    KdsManager().removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {
        
      });
    }
  }

  double get _todaySales {
    return OrderManager().getTotalSpent();
  }

  int get _preparedOrdersCount {
    return OrderManager().orders.length;
  }

  void _acceptOrder(Map<String, dynamic> order) {
    setState(() {
      _incomingOrders.remove(order);
      _preparingOrders.insert(
        0,
        {
          'id': order['id'],
          'customer': order['customer'],
          'items': order['items'],
          'note': order['note'],
          'total': order['total'],
          'time': 'Started just now',
          'prepStep': 'Cooking in Kitchen',
        },
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order ${order['id']} accepted and moved to kitchen preparation.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: brandColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _declineOrder(Map<String, dynamic> order) {
    setState(() {
      _incomingOrders.remove(order);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order ${order['id']} declined.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _markReady(Map<String, dynamic> order) {
    setState(() {
      _preparingOrders.remove(order);
      _readyOrders.insert(
        0,
        {
          'id': order['id'],
          'customer': order['customer'],
          'items': order['items'],
          'rider': 'Assigned Fleet Rider (Honda Click • MVC 1234)',
          'total': order['total'],
          'time': 'Packed just now',
          'riderStatus': 'Rider assigned & en route',
        },
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order ${order['id']} marked as Ready for Rider Hand-Over!',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _handOverToRider(Map<String, dynamic> order) {
    setState(() {
      _readyOrders.remove(order);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order ${order['id']} successfully handed over to delivery rider!',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: brandColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showEditStoreProfileModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return RestaurantEditProfileModal(
          currentStoreName: _storeName,
          currentPhone: _storePhone,
          currentAddress: _branchAddress,
          currentHours: _operatingHours,
          currentAvatar: _storeAvatarUrl,
          avatars: _storeAvatars,
          brandColor: brandColor,
          onTapUploadBusinessPermit: () {
            _showRestaurantBusinessIdModal(context);
          },
          onSave: (name, phone, address, hours, avatar) {
            setState(() {
              _storeName = name;
              _storePhone = phone;
              _branchAddress = address;
              _operatingHours = hours;
              _storeAvatarUrl = avatar;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Store profile and operating hours updated!',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: brandColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRestaurantBusinessIdModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return RestaurantBusinessIdModal(
          brandColor: brandColor,
          onSave: (permitType, permitNumber, permitPhoto, ownerIdPhoto) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Business Permit & ID ($permitType) submitted for verification!',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onLogOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const LoginScreen();
        },
      ),
      (route) {
        return false;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleSpacing: 18,
        title: Row(
          children: [
            Image.asset(
              'assets/images/gocrave_app_logo.png',
              height: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Transform.translate(
              offset: const Offset(-16, 0),
              child: Transform.scale(
                scale: 2.3,
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/images/gocrave_official_logo.png',
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.kitchen_rounded,
              color: Color(0xFF0F172A),
              size: 22,
            ),
            tooltip: 'Kitchen Display System (KDS)',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return MerchantKdsScreen(brandColor: brandColor);
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF0F172A),
                  size: 22,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF5622),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const RestaurantNotificationsScreen();
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: Color(0xFF0F172A),
              size: 22,
            ),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return RestaurantSettingsScreen(
                      merchantEmail: widget.merchantEmail,
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            if (_selectedTab < 5)
              RestaurantHeaderCard(
                staffName: _storeName,
                staffId: '#REST-501',
                avatarUrl: _storeAvatarUrl,
                isAcceptingOrders: _isAcceptingOrders,
                todaySales: _todaySales,
                preparedOrdersCount: _preparedOrdersCount,
                brandColor: brandColor,
                onAcceptingChanged: (val) {
                  setState(() {
                    _isAcceptingOrders = val;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _isAcceptingOrders
                            ? 'Store is now ACCEPTING orders.'
                            : 'Store is now CLOSED for new orders.',
                      ),
                      backgroundColor: _isAcceptingOrders
                          ? Colors.green
                          : Colors.grey[700],
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                onTapAvatar: () {
                  _showEditStoreProfileModal(context);
                },
              ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: _buildSelectedTabContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (index) {
            setState(() {
              _selectedTab = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: brandColor,
          unselectedItemColor: Colors.grey[500],
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          items: [
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  const Icon(Icons.inbox_rounded),
                  if (_incomingOrders.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: const Icon(
                Icons.inbox_rounded,
                size: 26,
              ),
              label: 'Incoming (${_incomingOrders.length})',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.outdoor_grill_rounded),
              activeIcon: const Icon(
                Icons.outdoor_grill_rounded,
                size: 26,
              ),
              label: 'Preparing (${_preparingOrders.length})',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.room_service_rounded),
              activeIcon: const Icon(
                Icons.room_service_rounded,
                size: 26,
              ),
              label: 'Ready (${_readyOrders.length})',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.inventory_2_rounded),
              activeIcon: const Icon(
                Icons.inventory_2_rounded,
                size: 26,
              ),
              label: 'Menu Stock',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: const Icon(
                Icons.chat_bubble_rounded,
                size: 26,
              ),
              label: 'Messages',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.store_rounded),
              activeIcon: const Icon(
                Icons.store_rounded,
                size: 26,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedTabContent() {
    switch (_selectedTab) {
      case 1:
        return RestaurantPreparingTab(
          preparingOrders: _preparingOrders,
          brandColor: brandColor,
          onMarkReady: _markReady,
        );
      case 2:
        return RestaurantReadyTab(
          readyOrders: _readyOrders,
          brandColor: brandColor,
          onHandOverToRider: _handOverToRider,
        );
      case 3:
        return RestaurantMenuStockTab(
          merchantStockStatus: _merchantStockStatus,
          brandColor: brandColor,
          onToggleStock: (title, val) {
            setState(() {
              _merchantStockStatus[title] = val;
            });
          },
        );
      case 4:
        return RestaurantMessagesTab(
          brandColor: brandColor,
        );
      case 5:
        return RestaurantProfileTab(
          storeName: _storeName,
          storePhone: _storePhone,
          branchAddress: _branchAddress,
          operatingHours: _operatingHours,
          avatarUrl: _storeAvatarUrl,
          todaySales: _todaySales,
          preparedOrdersCount: _preparedOrdersCount,
          brandColor: brandColor,
          onTapEditProfile: () {
            _showEditStoreProfileModal(context);
          },
          onTapBusinessPermit: () {
            _showRestaurantBusinessIdModal(context);
          },
          onTapSettings: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return RestaurantSettingsScreen(
                    merchantEmail: widget.merchantEmail,
                  );
                },
              ),
            );
          },
          onTapNotifications: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const RestaurantNotificationsScreen();
                },
              ),
            );
          },
          onLogOut: _onLogOut,
        );
      case 0:
      default:
        return RestaurantIncomingTab(
          isAcceptingOrders: _isAcceptingOrders,
          incomingOrders: _incomingOrders,
          brandColor: brandColor,
          onAcceptOrder: _acceptOrder,
          onDeclineOrder: _declineOrder,
        );
    }
  }
}
