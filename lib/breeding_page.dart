import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BreedingPage extends StatefulWidget {
  const BreedingPage({super.key});

  @override
  State<BreedingPage> createState() => _BreedingPageState();
}

class _BreedingPageState extends State<BreedingPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> _eweRecords = [];
  List<Map<String, dynamic>> _ramRecords = [];
  bool _isLoadingEwes = true;
  bool _isLoadingRams = true;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ewesSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ramsSub;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _listenToBreedingData();
  }

  @override
  void dispose() {
    _ewesSub?.cancel();
    _ramsSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _listenToBreedingData() {
    final db = FirebaseFirestore.instance;

    _ewesSub = db
        .collection('breeding_ewes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snap) {
        final list = snap.docs.map<Map<String, dynamic>>((doc) {
          final d = doc.data();
          return {
            'id': doc.id,
            'eweId': (d['eweId'] ?? 'EWE-NEW').toString(),
            'ramId': (d['ramId'] ?? 'RAM-NEW').toString(),
            'matingDate': (d['matingDate'] ?? '2026-10-01').toString(),
            'matingMethod': (d['matingMethod'] ?? 'Natural').toString(),
            'age': (d['age'] ?? '').toString(),
            'pregnancies': (d['pregnancies'] ?? '').toString(),
            'lambings': (d['lambings'] ?? '').toString(),
            'lambsBorn': (d['lambsBorn'] ?? 'Single').toString(),
            'matingAttempts': (d['matingAttempts'] ?? '').toString(),
            'heatDate': (d['heatDate'] ?? '').toString(),
            'pregnancyDiagnosis': (d['pregnancyDiagnosis'] ?? 'Yes').toString(),
            'lastLambingDate': (d['lastLambingDate'] ?? '').toString(),
            'reproductiveProblem': (d['reproductiveProblem'] ?? 'No').toString(),
            'pregnancyStatus': (d['pregnancyStatus'] ?? 'Yes').toString(),
          };
        }).toList();

        if (mounted) {
          setState(() {
            _eweRecords = list;
            _isLoadingEwes = false;
          });
        }
      },
      onError: (e) {
        if (!mounted) return;
        setState(() => _isLoadingEwes = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load ewe records: $e'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );

    _ramsSub = db
        .collection('breeding_rams')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snap) {
        final list = snap.docs.map<Map<String, dynamic>>((doc) {
          final d = doc.data();
          return {
            'id': doc.id,
            'ramId': (d['ramId'] ?? 'RAM-NEW').toString(),
            'age': (d['age'] ?? '').toString(),
            'breed': (d['breed'] ?? '').toString(),
            'bodyWeight': (d['bodyWeight'] ?? '').toString(),
            'bcs': (d['bcs'] ?? '').toString(),
            'breedingPerformance':
                (d['breedingPerformance'] ?? 'Good').toString(),
            'ewesServed': (d['ewesServed'] ?? '').toString(),
            'sire': (d['sire'] ?? '').toString(),
            'dam': (d['dam'] ?? '').toString(),
            'dateIntroduced': (d['dateIntroduced'] ?? '').toString(),
            'source': (d['source'] ?? 'Farm').toString(),
          };
        }).toList();

        if (mounted) {
          setState(() {
            _ramRecords = list;
            _isLoadingRams = false;
          });
        }
      },
      onError: (e) {
        if (!mounted) return;
        setState(() => _isLoadingRams = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load ram records: $e'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  Future<void> _saveEweRecord(
    Map<String, dynamic> record, {
    String? docId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      final col = FirebaseFirestore.instance.collection('breeding_ewes');
      if (docId != null && docId.isNotEmpty) {
        await col.doc(docId).update({
          ...record,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await col.add({
          ...record,
          'recordedByUid': user?.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(docId != null
              ? 'Updated ewe record ${record['eweId']}!'
              : 'Saved ewe record ${record['eweId']} permanently!'),
          backgroundColor: const Color(0xFF1B5E20),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save ewe record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteEweRecord(Map<String, dynamic> ewe) async {
    final String? docId = ewe['id']?.toString();
    if (docId == null || docId.isEmpty) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Ewe Record'),
        content: Text(
            'Are you sure you want to delete the breeding record for Ewe ${ewe['eweId']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('breeding_ewes')
          .doc(docId)
          .delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ewe record ${ewe['eweId']}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete ewe record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveRamRecord(
    Map<String, dynamic> record, {
    String? docId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      final col = FirebaseFirestore.instance.collection('breeding_rams');
      if (docId != null && docId.isNotEmpty) {
        await col.doc(docId).update({
          ...record,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await col.add({
          ...record,
          'recordedByUid': user?.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(docId != null
              ? 'Updated ram record ${record['ramId']}!'
              : 'Saved ram record ${record['ramId']} permanently!'),
          backgroundColor: const Color(0xFF1B5E20),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save ram record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteRamRecord(Map<String, dynamic> ram) async {
    final String? docId = ram['id']?.toString();
    if (docId == null || docId.isEmpty) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Ram Record'),
        content: Text(
            'Are you sure you want to delete the registry record for Ram ${ram['ramId']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('breeding_rams')
          .doc(docId)
          .delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ram record ${ram['ramId']}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete ram record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // --- EWE MODAL FORM (Add & Edit) ---
  void _showEweDialog({Map<String, dynamic>? existing}) {
    final String? docId = existing?['id']?.toString();
    final eweIdController =
        TextEditingController(text: existing?['eweId']?.toString() ?? '');
    final ramIdController =
        TextEditingController(text: existing?['ramId']?.toString() ?? '');
    final matingDateController =
        TextEditingController(text: existing?['matingDate']?.toString() ?? '');
    final ageController =
        TextEditingController(text: existing?['age']?.toString() ?? '');
    final pregnanciesController =
        TextEditingController(text: existing?['pregnancies']?.toString() ?? '');
    final lambingsController =
        TextEditingController(text: existing?['lambings']?.toString() ?? '');
    final attemptsController = TextEditingController(
        text: existing?['matingAttempts']?.toString() ?? '');
    final heatDateController =
        TextEditingController(text: existing?['heatDate']?.toString() ?? '');
    final lastLambingDateController = TextEditingController(
        text: existing?['lastLambingDate']?.toString() ?? '');

    String matingMethod =
        ['Natural', 'AI'].contains(existing?['matingMethod'])
            ? existing!['matingMethod'].toString()
            : 'Natural';
    String lambsBorn =
        ['Single', 'Twins', 'Triplets'].contains(existing?['lambsBorn'])
            ? existing!['lambsBorn'].toString()
            : 'Single';
    String pregnancyDiagnosis =
        ['Yes', 'No'].contains(existing?['pregnancyDiagnosis'])
            ? existing!['pregnancyDiagnosis'].toString()
            : 'Yes';
    String reproductiveProblem =
        ['Yes', 'No'].contains(existing?['reproductiveProblem'])
            ? existing!['reproductiveProblem'].toString()
            : 'No';
    String pregnancyStatus =
        ['Yes', 'No'].contains(existing?['pregnancyStatus'])
            ? existing!['pregnancyStatus'].toString()
            : 'Yes';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          const primaryGreen = Color(0xFF1B5E20);

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    docId != null
                        ? 'Edit Ewe Breeding Details'
                        : 'Record Ewe Breeding Details',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: eweIdController,
                          decoration: const InputDecoration(
                              labelText: 'Ewe ID',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: ramIdController,
                          decoration: const InputDecoration(
                              labelText: 'Ram ID',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: matingDateController,
                          decoration: const InputDecoration(
                            labelText: 'Mating Date (YYYY-MM-DD)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: matingMethod,
                          isExpanded: true,
                          items: ['Natural', 'AI']
                              .map((m) =>
                                  DropdownMenuItem(value: m, child: Text(m)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => matingMethod = v!),
                          decoration: const InputDecoration(
                              labelText: 'Mating Method',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ageController,
                          decoration: const InputDecoration(
                              labelText: 'Age (e.g. 2 Yrs)',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: pregnanciesController,
                          decoration: const InputDecoration(
                              labelText: 'No. of Pregnancies',
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: lambingsController,
                          decoration: const InputDecoration(
                              labelText: 'No. of Lambings',
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: lambsBorn,
                          isExpanded: true,
                          items: ['Single', 'Twins', 'Triplets']
                              .map((l) =>
                                  DropdownMenuItem(value: l, child: Text(l)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => lambsBorn = v!),
                          decoration: const InputDecoration(
                              labelText: 'Lambs Born',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: attemptsController,
                          decoration: const InputDecoration(
                              labelText: 'Mating Attempts',
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: heatDateController,
                          decoration: const InputDecoration(
                              labelText: 'Observed Heat Date',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: pregnancyDiagnosis,
                          isExpanded: true,
                          items: ['Yes', 'No']
                              .map((p) =>
                                  DropdownMenuItem(value: p, child: Text(p)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => pregnancyDiagnosis = v!),
                          decoration: const InputDecoration(
                              labelText: 'Pregnancy Diagnosis',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: pregnancyStatus,
                          isExpanded: true,
                          items: ['Yes', 'No']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => pregnancyStatus = v!),
                          decoration: const InputDecoration(
                              labelText: 'Pregnancy Status',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: lastLambingDateController,
                          decoration: const InputDecoration(
                              labelText: 'Last Lambing Date',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: reproductiveProblem,
                          isExpanded: true,
                          items: ['Yes', 'No']
                              .map((r) =>
                                  DropdownMenuItem(value: r, child: Text(r)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => reproductiveProblem = v!),
                          decoration: const InputDecoration(
                              labelText: 'Reproductive Problem',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                      onPressed: () async {
                        final record = {
                          'eweId': eweIdController.text.trim().isEmpty
                              ? 'EWE-NEW'
                              : eweIdController.text.trim(),
                          'ramId': ramIdController.text.trim().isEmpty
                              ? 'RAM-NEW'
                              : ramIdController.text.trim(),
                          'matingDate': matingDateController.text.trim().isEmpty
                              ? DateTime.now()
                                  .toIso8601String()
                                  .split('T')[0]
                              : matingDateController.text.trim(),
                          'matingMethod': matingMethod,
                          'age': ageController.text.trim(),
                          'pregnancies': pregnanciesController.text.trim(),
                          'lambings': lambingsController.text.trim(),
                          'lambsBorn': lambsBorn,
                          'matingAttempts': attemptsController.text.trim(),
                          'heatDate': heatDateController.text.trim(),
                          'pregnancyDiagnosis': pregnancyDiagnosis,
                          'lastLambingDate': lastLambingDateController.text.trim(),
                          'reproductiveProblem': reproductiveProblem,
                          'pregnancyStatus': pregnancyStatus,
                        };
                        Navigator.pop(ctx);
                        await _saveEweRecord(record, docId: docId);
                      },
                      child: Text(
                          docId != null ? 'Update Ewe Record' : 'Save Ewe Record',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- RAM MODAL FORM (Add & Edit) ---
  void _showRamDialog({Map<String, dynamic>? existing}) {
    final String? docId = existing?['id']?.toString();
    final ramIdController =
        TextEditingController(text: existing?['ramId']?.toString() ?? '');
    final ageController =
        TextEditingController(text: existing?['age']?.toString() ?? '');
    final breedController =
        TextEditingController(text: existing?['breed']?.toString() ?? '');
    final weightController =
        TextEditingController(text: existing?['bodyWeight']?.toString() ?? '');
    final bcsController =
        TextEditingController(text: existing?['bcs']?.toString() ?? '');
    final servedController =
        TextEditingController(text: existing?['ewesServed']?.toString() ?? '');
    final sireController =
        TextEditingController(text: existing?['sire']?.toString() ?? '');
    final damController =
        TextEditingController(text: existing?['dam']?.toString() ?? '');
    final introDateController = TextEditingController(
        text: existing?['dateIntroduced']?.toString() ?? '');

    String breedingPerformance =
        ['Good', 'Poor'].contains(existing?['breedingPerformance'])
            ? existing!['breedingPerformance'].toString()
            : 'Good';
    String source =
        ['Farm', 'Borrowed', 'Transfer'].contains(existing?['source'])
            ? existing!['source'].toString()
            : 'Farm';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          const primaryGreen = Color(0xFF1B5E20);

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    docId != null
                        ? 'Edit Ram Profile Details'
                        : 'Record Ram Profile Details',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ramIdController,
                          decoration: const InputDecoration(
                              labelText: 'Ram ID',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: ageController,
                          decoration: const InputDecoration(
                              labelText: 'Age', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: breedController,
                          decoration: const InputDecoration(
                              labelText: 'Breed', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: weightController,
                          decoration: const InputDecoration(
                              labelText: 'Body Weight (kg)',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: bcsController,
                          decoration: const InputDecoration(
                              labelText: 'Body Condition Score (1-5)',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: breedingPerformance,
                          isExpanded: true,
                          items: ['Good', 'Poor']
                              .map((bp) =>
                                  DropdownMenuItem(value: bp, child: Text(bp)))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => breedingPerformance = v!),
                          decoration: const InputDecoration(
                              labelText: 'Breeding Performance',
                              border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: servedController,
                          decoration: const InputDecoration(
                              labelText: 'No. of Ewes Served',
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: source,
                          isExpanded: true,
                          items: ['Farm', 'Borrowed', 'Transfer']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setModalState(() => source = v!),
                          decoration: const InputDecoration(
                              labelText: 'Source', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: sireController,
                          decoration: const InputDecoration(
                              labelText: 'Sire ID',
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: damController,
                          decoration: const InputDecoration(
                              labelText: 'Dam ID', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: introDateController,
                    decoration: const InputDecoration(
                        labelText: 'Date Introduced (YYYY-MM-DD)',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                      onPressed: () async {
                        final record = {
                          'ramId': ramIdController.text.trim().isEmpty
                              ? 'RAM-NEW'
                              : ramIdController.text.trim(),
                          'age': ageController.text.trim(),
                          'breed': breedController.text.trim(),
                          'bodyWeight': weightController.text.trim(),
                          'bcs': bcsController.text.trim(),
                          'breedingPerformance': breedingPerformance,
                          'ewesServed': servedController.text.trim(),
                          'sire': sireController.text.trim(),
                          'dam': damController.text.trim(),
                          'dateIntroduced': introDateController.text.trim(),
                          'source': source,
                        };
                        Navigator.pop(ctx);
                        await _saveRamRecord(record, docId: docId);
                      },
                      child: Text(
                          docId != null ? 'Update Ram Record' : 'Save Ram Record',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Calculate delivery date 5 months after mating
  String _calculateDeliveryDate(String matingDateStr) {
    try {
      final date = DateTime.parse(matingDateStr);
      final delivery = DateTime(date.year, date.month + 5, date.day);
      return '${delivery.year}-${delivery.month.toString().padLeft(2, '0')}-${delivery.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return '5 Months Post-Mating';
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: primaryGreen,
              unselectedLabelColor: Colors.grey,
              indicatorColor: primaryGreen,
              tabs: const [
                Tab(icon: Icon(Icons.female), text: 'Ewe Registry'),
                Tab(icon: Icon(Icons.male), text: 'Ram Registry'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // EWE TAB
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Ewe Breeding Records',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen),
                            onPressed: () => _showEweDialog(),
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: const Text('Add Ewe Record',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_isLoadingEwes)
                        const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(),
                        )
                      else if (_eweRecords.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(
                            child: Text(
                                'No ewe breeding records yet. Tap "Add Ewe Record" to save one.'),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _eweRecords.length,
                          itemBuilder: (context, index) {
                            final ewe = _eweRecords[index];
                            final bool isPregnant =
                                ewe['pregnancyDiagnosis'] == 'Yes' &&
                                    ewe['pregnancyStatus'] == 'Yes';
                            final String expectedDelivery =
                                _calculateDeliveryDate(ewe['matingDate']);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Ewe ID: ${ewe['eweId']} | Ram Served: ${ewe['ramId']}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Chip(
                                        label: Text(
                                          isPregnant
                                              ? 'Pregnant'
                                              : 'Not Pregnant',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11),
                                        ),
                                        backgroundColor: isPregnant
                                            ? primaryGreen
                                            : Colors.grey,
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  Text(
                                      'Mating Method: ${ewe['matingMethod']} | Attempts: ${ewe['matingAttempts']} | Mating Date: ${ewe['matingDate']}'),
                                  Text(
                                      'Age: ${ewe['age']} | Pregnancies: ${ewe['pregnancies']} | Lambings: ${ewe['lambings']} | Lambs: ${ewe['lambsBorn']}'),
                                  Text(
                                      'Observed Heat: ${ewe['heatDate']} | Last Lambing: ${ewe['lastLambingDate']}'),
                                  Text(
                                      'Reproductive Issues: ${ewe['reproductiveProblem']}'),
                                  if (isPregnant) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: Colors.amber.shade600),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.notifications_active,
                                              color: Colors.amber),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Delivery Alert: Expected Delivery on $expectedDelivery (5 Months Post-Mating)',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.amber.shade900,
                                                  fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _showEweDialog(existing: ewe),
                                        icon: const Icon(Icons.edit_outlined,
                                            size: 18, color: primaryGreen),
                                        label: const Text('Edit',
                                            style:
                                                TextStyle(color: primaryGreen)),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: () => _deleteEweRecord(ewe),
                                        icon: const Icon(Icons.delete_outline,
                                            size: 18, color: Colors.redAccent),
                                        label: const Text('Delete',
                                            style: TextStyle(
                                                color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),

                // RAM TAB
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Ram Registry Records',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen),
                            onPressed: () => _showRamDialog(),
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: const Text('Add Ram Record',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_isLoadingRams)
                        const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(),
                        )
                      else if (_ramRecords.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(
                            child: Text(
                                'No ram registry records yet. Tap "Add Ram Record" to save one.'),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _ramRecords.length,
                          itemBuilder: (context, index) {
                            final ram = _ramRecords[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Ram ID: ${ram['ramId']} (${ram['breed']})',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Chip(
                                        label: Text(
                                            'Performance: ${ram['breedingPerformance']}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11)),
                                        backgroundColor:
                                            ram['breedingPerformance'] == 'Good'
                                                ? primaryGreen
                                                : Colors.redAccent,
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  Text(
                                      'Age: ${ram['age']} | Weight: ${ram['bodyWeight']} | BCS: ${ram['bcs']}'),
                                  Text(
                                      'Ewes Served: ${ram['ewesServed']} | Source: ${ram['source']} | Date Intro: ${ram['dateIntroduced']}'),
                                  Text(
                                      'Pedigree: Sire (${ram['sire']}) x Dam (${ram['dam']})'),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _showRamDialog(existing: ram),
                                        icon: const Icon(Icons.edit_outlined,
                                            size: 18, color: primaryGreen),
                                        label: const Text('Edit',
                                            style:
                                                TextStyle(color: primaryGreen)),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: () => _deleteRamRecord(ram),
                                        icon: const Icon(Icons.delete_outline,
                                            size: 18, color: Colors.redAccent),
                                        label: const Text('Delete',
                                            style: TextStyle(
                                                color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}