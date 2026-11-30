import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'theme.dart';

import 'sheep_page.dart';
import 'dashboard_page.dart';
import 'login_page.dart';
import 'secretary_page.dart';
import 'treasurer_page.dart';
import 'members_page.dart';
import 'vet_page.dart';
import 'health_records_page.dart';
import 'breeding_page.dart';
import 'admin_page.dart';
import 'notes_page.dart';
import 'nutrition_page.dart';
import 'public_website_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Fixes "Unable to establish connection on channel" on web
  FirebaseFirestore.instance.settings = const Settings(
    webExperimentalForceLongPolling: true,
  );

  runApp(const TuiymetApp());
}

class TuiymetApp extends StatefulWidget {
  const TuiymetApp({super.key});

  @override
  State<TuiymetApp> createState() => _TuiymetAppState();
}

class _TuiymetAppState extends State<TuiymetApp> {
  bool _showAuthScreen = !kIsWeb;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tuiymet Farmers Group',
      debugShowCheckedModeBanner: false,
      theme: toiwetTheme,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final width = mediaQuery.size.width;

        // Gently scale text down on narrow viewports so long labels fit cleanly
        final double responsiveScale =
            width < 360 ? 0.85 : (width < 380 ? 0.92 : 1.0);

        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(responsiveScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const MainNavigationScreen();
          }
          if (!_showAuthScreen && kIsWeb) {
            return PublicWebsitePage(
              onOpenLogin: () => setState(() => _showAuthScreen = true),
              onOpenSignUp: () => setState(() => _showAuthScreen = true),
            );
          }
          return const LoginPage();
        },
      ),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const MainNavigationScreen(),
        '/website': (context) => PublicWebsitePage(
              onOpenLogin: () =>
                  Navigator.pushReplacementNamed(context, '/login'),
              onOpenSignUp: () =>
                  Navigator.pushReplacementNamed(context, '/login'),
            ),
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _initialRouteApplied = false;

  // ---- Live data from Firestore ----
  String _storedRole = 'Member';
  String _position = 'Member';
  bool _isGranted = false;
  bool _roleLoaded = false;

  // ---- New member notifications ----
  final Set<String> _knownPendingUids = {};
  bool _usersInitialized = false;
  bool _autoPopupShown = false;

  bool get _canSeeNotifications =>
      _storedRole == 'Admin' || _position == 'Secretary';

  List<Map<String, dynamic>> _members = [];

  final Map<String, List<int>> _roleModuleAccess = {
    'Chairperson': [],
    'Secretary': [],
    'Treasurer': [],
    'Vet': [],
    'Member': [],
  };

  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, String>> _announcements = [];

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _ownSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _usersSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _accessSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _announcementsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _transactionsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _appointmentsSub;

  String _myName = '';
  bool _creatingOwnRecord = false;
  List<Map<String, dynamic>> _appointments = [];
  final Set<String> _knownPendingAppointments = {};
  bool _appointmentsInitialized = false;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  @override
  void dispose() {
    _ownSub?.cancel();
    _usersSub?.cancel();
    _accessSub?.cancel();
    _announcementsSub?.cancel();
    _transactionsSub?.cancel();
    _appointmentsSub?.cancel();
    super.dispose();
  }

  void _startListening() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _roleLoaded = true;
      return;
    }
    final db = FirebaseFirestore.instance;

    _ownSub = db.collection('users').doc(user.uid).snapshots().listen(
      (snap) {
        final d = snap.data();
        if (!snap.exists) {
          _createOwnRecord(user);
        }
        if (!mounted) return;
        setState(() {
          _storedRole = (d?['role'] as String?) ?? 'Member';
          _position = (d?['position'] as String?) ?? 'Member';
          _isGranted = (d?['isGranted'] as bool?) ?? false;
          _myName = (d?['name'] as String?) ?? '';
          _roleLoaded = true;

          // Take approved regular Members straight to the Members Page (index 4)
          if (!_initialRouteApplied &&
              _storedRole != 'Admin' &&
              _position == 'Member' &&
              _isGranted) {
            _currentIndex = 4;
            _initialRouteApplied = true;
          }
        });
        _syncAppointmentsListener();
      },
      onError: (_) {
        if (mounted) {
          setState(() => _roleLoaded = true);
        }
      },
    );

    _usersSub = db.collection('users').snapshots().listen(
      (snap) {
        final list = <Map<String, dynamic>>[];
        for (final doc in snap.docs) {
          final d = doc.data();
          if ((d['role'] ?? 'Member') == 'Admin') continue;
          final email = (d['email'] ?? '').toString();
          final granted = (d['isGranted'] as bool?) ?? false;
          final rejected = (d['requestRejected'] as bool?) ?? false;
          list.add({
            'uid': doc.id,
            'name': (d['name'] ??
                    (email.contains('@') ? email.split('@').first : 'Member'))
                .toString(),
            'email': email,
            'id': (d['idNumber'] ?? '').toString(),
            'phone': (d['phone'] ?? '').toString(),
            'flockSize': (d['flockSize'] ?? '').toString(),
            'location': (d['location'] ?? '').toString(),
            'farmNo': (d['farmNo'] ?? '').toString(),
            'gender': (d['gender'] ?? '').toString(),
            'rank': (d['position'] ?? 'Member').toString(),
            'isGranted': granted,
            'requestRejected': rejected,
            'hasPendingRequest': !granted && !rejected,
          });
        }
        list.sort((a, b) => (a['name'] as String)
            .toLowerCase()
            .compareTo((b['name'] as String).toLowerCase()));
        for (int i = 0; i < list.length; i++) {
          list[i]['memberNo'] = (i + 1).toString().padLeft(2, '0');
        }
        final pendingNow = list
            .where((m) => m['hasPendingRequest'] == true)
            .map((m) => m['uid'] as String)
            .toSet();

        if (_usersInitialized && _canSeeNotifications) {
          for (final m in list) {
            final uid = m['uid'] as String;
            if (pendingNow.contains(uid) && !_knownPendingUids.contains(uid)) {
              _showNewMemberToast(m['name'].toString());
            }
          }
        }
        _knownPendingUids
          ..clear()
          ..addAll(pendingNow);
        _usersInitialized = true;

        if (mounted) {
          setState(() => _members = list);
        }
      },
      onError: (e) => _showLoadError('members', e),
    );

    _announcementsSub = db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .listen(
      (snap) {
        final list = snap.docs.map<Map<String, String>>((doc) {
          final d = doc.data();
          return {
            'title': (d['title'] ?? '').toString(),
            'date': (d['date'] ?? '').toString(),
            'content': (d['content'] ?? '').toString(),
            'by': (d['by'] ?? '').toString(),
          };
        }).toList();
        if (mounted) {
          setState(() => _announcements = list);
        }
      },
      onError: (e) => _showLoadError('announcements', e),
    );

    _transactionsSub = db
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .listen(
      (snap) {
        final list = snap.docs.map<Map<String, dynamic>>((doc) {
          final d = doc.data();
          final rawAmount = d['amount'];
          final double amount = rawAmount is num
              ? rawAmount.toDouble()
              : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;
          return {
            'id': doc.id,
            'title': (d['title'] ?? d['description'] ?? '').toString(),
            'date': (d['date'] ?? '').toString(),
            'amount': amount,
            'isCredit': (d['isCredit'] as bool?) ??
                ((d['type']?.toString().toLowerCase() == 'credit') ||
                    (d['type']?.toString().toLowerCase() == 'income')),
          };
        }).toList();
        if (mounted) {
          setState(() => _transactions = list);
        }
      },
      onError: (e) => _showLoadError('transactions', e),
    );

    _accessSub = db.collection('config').doc('roleAccess').snapshots().listen(
      (snap) {
        final d = snap.data();
        if (d == null || !mounted) return;
        setState(() {
          d.forEach((role, value) {
            if (value is List) {
              _roleModuleAccess[role] =
                  value.map<int>((e) => (e as num).toInt()).toList();
            }
          });
        });
      },
      onError: (_) {},
    );
  }

  void _showLoadError(String what, Object e) {
    debugPrint('Firestore error loading $what: $e');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not load $what: $e'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 15),
      ),
    );
  }

  Future<void> _saveMember(String? uid, Map<String, dynamic> updated) async {
    if (uid == null || uid.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'position': updated['rank'] ?? 'Member',
        'isGranted': updated['isGranted'] ?? false,
        if (updated.containsKey('requestRejected'))
          'requestRejected': updated['requestRejected'],
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save changes: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _updateMemberRole(int index, Map<String, dynamic> updated) {
    final String? uid =
        (updated['uid'] ?? _members[index]['uid'])?.toString();
    setState(() => _members[index] = {..._members[index], ...updated});
    _saveMember(uid, updated);
  }

  Future<void> _saveRoleAccess(String role, List<int> modules) async {
    try {
      await FirebaseFirestore.instance
          .collection('config')
          .doc('roleAccess')
          .set({role: modules}, SetOptions(merge: true));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save tile access: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _addTransaction(Map<String, dynamic> tx) async {
    final user = FirebaseAuth.instance.currentUser;
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final double amount = (tx['amount'] as num?)?.toDouble() ?? 0.0;
    final bool isCredit = (tx['isCredit'] as bool?) ?? true;

    try {
      await FirebaseFirestore.instance.collection('transactions').add({
        'title': (tx['title'] ?? '').toString(),
        'date': ((tx['date'] ?? '').toString().isEmpty)
            ? today
            : tx['date'].toString(),
        'amount': amount,
        'isCredit': isCredit,
        'type': isCredit ? 'Credit' : 'Debit',
        'recordedByUid': user?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save transaction: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  double get _totalFunds {
    double total = 0;
    for (final tx in _transactions) {
      final double amount = (tx['amount'] as num).toDouble();
      if (tx['isCredit'] == true) {
        total += amount;
      } else {
        total -= amount;
      }
    }
    return total;
  }

  List<Map<String, String>> get _formattedMembersList {
    return _members.map<Map<String, String>>((m) {
      return {
        'memberNo': m['memberNo']?.toString() ?? '',
        'name': m['name']?.toString() ?? '',
        'id': m['id']?.toString() ?? '',
        'phone': m['phone']?.toString() ?? '',
        'flockSize': m['flockSize']?.toString() ?? '',
        'location': m['location']?.toString() ?? '',
        'farmNo': m['farmNo']?.toString() ?? '',
        'gender': m['gender']?.toString() ?? '',
        'rank': m['rank']?.toString() ?? 'Member',
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (!_roleLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final bool isAdmin = _storedRole == 'Admin';
    final String activeRole = isAdmin ? 'Admin' : _position;
    final bool isGranted = isAdmin ? true : _isGranted;
    final List<Map<String, dynamic>> pendingMembers =
        _members.where((m) => m['hasPendingRequest'] == true).toList();
    final int pendingAppointmentCount =
        _appointments.where((a) => a['status'] == 'Pending').length;

    if (isAdmin && !_autoPopupShown && pendingMembers.isNotEmpty) {
      _autoPopupShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showPendingDialog(pendingMembers);
      });
    }

    final List<int> currentActiveIndexes =
        _roleModuleAccess[activeRole] ?? <int>[];

    final pages = <Widget>[
      DashboardPage(
        memberCount: _members.length,
        totalFunds: _totalFunds,
        userRole: activeRole,
        isGranted: isGranted,
        onSelectModule: (index) => setState(() => _currentIndex = index),
        membersList: _formattedMembersList,
        announcementsList: _announcements,
        activeModuleIndexes: currentActiveIndexes,
      ),
      AdminPage(
        memberRoles: _members,
        roleModuleAccess: _roleModuleAccess,
        onUpdateMemberRole: _updateMemberRole,
        onUpdateRoleModules: (role, updatedModules) {
          final modules = List<int>.from(updatedModules);
          setState(() => _roleModuleAccess[role] = modules);
          _saveRoleAccess(role, modules);
        },
        onAddRole: (newRole) {
          setState(() {
            _roleModuleAccess.putIfAbsent(newRole, () => <int>[]);
          });
          _saveRoleAccess(newRole, _roleModuleAccess[newRole] ?? <int>[]);
        },
      ),
      SecretaryPage(
        members: _formattedMembersList,
        announcements: _announcements,
        memberRoles: _members,
        onUpdateMemberRole: _updateMemberRole,
        onAddMember: (member) => setState(() => _members.add(member)),
        onUpdateMember: (index, updatedMember) =>
            setState(() => _members[index] = updatedMember),
        onDeleteMember: (index) => setState(() => _members.removeAt(index)),
        onPostAnnouncement: (announcement) => _postAnnouncement(announcement),
      ),
      TreasurerPage(
        transactions: _transactions,
        totalFunds: _totalFunds,
        onAddTransaction: _addTransaction,
      ),
      const MembersViewPage(),
      SheepPage(),
      VetPage(
        onPostAnnouncement: (announcement) => _postAnnouncement(announcement),
      ),
      const healthRecordsPage(),
      const BreedingPage(),
      const NotesPage(),
      const NutritionPage(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/sheep.jpeg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.18)),
          ),
          SafeArea(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      if (_currentIndex != 0) ...[
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(6),
                          icon: const Icon(Icons.arrow_back,
                              color: Color(0xFF1B5E20)),
                          onPressed: () => setState(() => _currentIndex = 0),
                          tooltip: 'Back to Dashboard',
                        ),
                        const SizedBox(width: 6),
                      ] else ...[
                        const Icon(Icons.eco,
                            color: Color(0xFF1B5E20), size: 26),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          _getScreenTitle(_currentIndex),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (_canSeeNotifications) ...[
                        Badge(
                          isLabelVisible: pendingMembers.isNotEmpty,
                          label: Text('${pendingMembers.length}'),
                          child: IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            icon: const Icon(Icons.notifications_outlined,
                                color: Color(0xFF1B5E20)),
                            tooltip: 'New members',
                            onPressed: () => _showPendingDialog(pendingMembers),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (_position == 'Vet' && !isAdmin) ...[
                        Badge(
                          isLabelVisible: pendingAppointmentCount > 0,
                          label: Text('$pendingAppointmentCount'),
                          child: IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                            icon: const Icon(Icons.event_available_outlined,
                                color: Color(0xFF1B5E20)),
                            tooltip: 'Vet appointments',
                            onPressed: _showAppointmentsDialog,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          activeRole,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        backgroundColor:
                            const Color(0xFF1B5E20).withValues(alpha: 0.12),
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(6),
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (!context.mounted) return;
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        tooltip: 'Logout',
                      ),
                    ],
                  ),
                ),
                Expanded(child: pages[_currentIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createOwnRecord(User user) async {
    if (_creatingOwnRecord) return;
    _creatingOwnRecord = true;
    try {
      final String email = (user.email ?? '').toLowerCase();
      final String name =
          (user.displayName != null && user.displayName!.trim().isNotEmpty)
              ? user.displayName!.trim()
              : (email.contains('@') ? email.split('@').first : 'Member');
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': email,
        'name': name,
        'role': 'Member',
        'position': 'Member',
        'isGranted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _creatingOwnRecord = false;
      _showLoadError('your profile', e);
    }
  }

  Future<void> _postAnnouncement(Map<String, String> a) async {
    final user = FirebaseAuth.instance.currentUser;
    final String who = _storedRole == 'Admin' ? 'Admin' : _position;
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      await FirebaseFirestore.instance.collection('announcements').add({
        'title': a['title'] ?? '',
        'date': (a['date'] ?? '').isEmpty ? today : a['date'],
        'content': a['content'] ?? '',
        'by': _myName.isNotEmpty ? '$_myName ($who)' : who,
        'authorUid': user?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not post announcement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _syncAppointmentsListener() {
    final bool isVet = _position == 'Vet';
    if (isVet && _appointmentsSub == null) {
      _appointmentsSub = FirebaseFirestore.instance
          .collection('appointments')
          .snapshots()
          .listen(
        (snap) {
          final list = snap.docs
              .map<Map<String, dynamic>>((doc) => {...doc.data(), 'id': doc.id})
              .toList();
          int stamp(Map<String, dynamic> m) =>
              (m['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
              DateTime.now().millisecondsSinceEpoch;
          list.sort((a, b) => stamp(b).compareTo(stamp(a)));

          final pendingNow = list
              .where((a) => a['status'] == 'Pending')
              .map((a) => a['id'] as String)
              .toSet();

          if (_appointmentsInitialized) {
            for (final a in list) {
              final id = a['id'] as String;
              if (pendingNow.contains(id) &&
                  !_knownPendingAppointments.contains(id)) {
                _showNewAppointmentToast(
                    (a['memberName'] ?? 'A member').toString(),
                    (a['date'] ?? '').toString());
              }
            }
          }
          _knownPendingAppointments
            ..clear()
            ..addAll(pendingNow);
          _appointmentsInitialized = true;

          if (mounted) {
            setState(() => _appointments = list);
          }
        },
        onError: (e) => _showLoadError('appointments', e),
      );
    } else if (!isVet && _appointmentsSub != null) {
      _appointmentsSub?.cancel();
      _appointmentsSub = null;
      _knownPendingAppointments.clear();
      _appointmentsInitialized = false;
      if (mounted) {
        setState(() => _appointments = []);
      }
    }
  }

  void _showNewAppointmentToast(String memberName, String date) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('New vet appointment request from $memberName for $date'),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: _showAppointmentsDialog,
        ),
      ),
    );
  }

  void _showAppointmentsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vet appointments'),
        content: SizedBox(
          width: 480,
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('appointments')
                .snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Text('Could not load appointments: ${snap.error}');
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data!.docs.where((d) {
                final st = d.data()['status'];
                return st == 'Pending' || st == 'Confirmed';
              }).toList();
              docs.sort((a, b) => (a.data()['date'] ?? '')
                  .toString()
                  .compareTo((b.data()['date'] ?? '').toString()));

              if (docs.isEmpty) {
                return const Text('No open appointments right now.');
              }
              return ListView(
                shrinkWrap: true,
                children: docs.map((doc) {
                  final d = doc.data();
                  final bool isPending = d['status'] == 'Pending';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  (d['farmerName'] ?? '').toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15),
                                ),
                              ),
                              Chip(
                                label: Text(d['status'].toString(),
                                    style: const TextStyle(fontSize: 11)),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          Text(
                              'Booked by: ${d['memberName'] ?? ''} (${d['memberEmail'] ?? ''})'),
                          Text(
                              'Date: ${d['date'] ?? ''}   Fee: KES ${d['fee'] ?? ''}'),
                          Text('Reason: ${d['reason'] ?? ''}'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isPending) ...[
                                TextButton(
                                  onPressed: () => doc.reference
                                      .update({'status': 'Declined'}),
                                  child: const Text('Decline'),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => doc.reference
                                      .update({'status': 'Confirmed'}),
                                  child: const Text('Confirm'),
                                ),
                              ] else
                                ElevatedButton(
                                  onPressed: () => doc.reference
                                      .update({'status': 'Completed'}),
                                  child: const Text('Mark done'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showNewMemberToast(String name) {
    if (!mounted) return;
    final bool isAdmin = _storedRole == 'Admin';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('New member signed up: $name'),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: () {
            if (isAdmin) {
              _showPendingDialog(_members
                  .where((m) => m['hasPendingRequest'] == true)
                  .toList());
            } else {
              setState(() => _currentIndex = 2);
            }
          },
        ),
      ),
    );
  }

  void _showPendingDialog(List<Map<String, dynamic>> pending) {
    final bool isAdmin = _storedRole == 'Admin';
    final List<Map<String, dynamic>> items = List.of(pending);

    final List<String> positions = [
      'Member',
      ..._roleModuleAccess.keys.where((r) => r != 'Member'),
    ];
    final Map<String, String> chosen = {
      for (final m in items)
        m['uid'].toString(): positions.contains(m['rank'])
            ? m['rank'].toString()
            : 'Member',
    };

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> grant(Map<String, dynamic> m) async {
            final String uid = m['uid'].toString();
            final String position = chosen[uid] ?? 'Member';
            await _saveMember(uid, {
              'rank': position,
              'isGranted': true,
              'requestRejected': false,
            });
            setDialogState(() => items.removeWhere((x) => x['uid'] == m['uid']));
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${m['name']} now has access as $position'),
                  backgroundColor: const Color(0xFF2E7D32),
                ),
              );
            }
          }

          return AlertDialog(
            title: const Text('New members awaiting access'),
            content: SizedBox(
              width: 460,
              child: items.isEmpty
                  ? const Text('No new members waiting right now.')
                  : ListView(
                      shrinkWrap: true,
                      children: items.map((m) {
                        final String uid = m['uid'].toString();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.person_add_alt_1,
                                    color: Color(0xFF1B5E20)),
                                title: Text(m['name'].toString()),
                                subtitle: Text(m['email'].toString()),
                              ),
                              if (isAdmin)
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        key: ValueKey('pos_$uid'),
                                        initialValue: chosen[uid],
                                        decoration: const InputDecoration(
                                          labelText: 'Assign position',
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                        items: positions
                                            .map((r) => DropdownMenuItem(
                                                value: r, child: Text(r)))
                                            .toList(),
                                        onChanged: (val) => setDialogState(
                                            () => chosen[uid] = val ?? 'Member'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () => grant(m),
                                      child: const Text('Grant access'),
                                    ),
                                  ],
                                ),
                              const Divider(),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              if (isAdmin && items.length > 1)
                TextButton(
                  onPressed: () async {
                    for (final m in List.of(items)) {
                      await grant(m);
                    }
                  },
                  child: const Text('Grant all'),
                ),
              if (items.isNotEmpty && !isAdmin)
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() => _currentIndex = 2);
                  },
                  child: const Text('Open Secretary Desk'),
                ),
            ],
          );
        },
      ),
    );
  }

  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Dashboard Workspace';
      case 1:
        return 'Admin Control Panel';
      case 2:
        return 'Secretary Workspace';
      case 3:
        return 'Treasurer Workspace';
      case 4:
        return 'Members View';
      case 5:
        return 'Sheep Management';
      case 6:
        return 'Vet Services';
      case 7:
        return 'Health Records';
      case 8:
        return 'Breeding Management';
      case 9:
        return 'Management Notes';
      case 10:
        return 'Nutrition and Feeds';
      default:
        return 'Dashboard';
    }
  }
}