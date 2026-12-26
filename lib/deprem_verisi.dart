import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

import 'grafik.dart';

class VeriGetirSayfasi extends StatefulWidget {
  final String mac;
  const VeriGetirSayfasi({Key? key, required this.mac}) : super(key: key);

  @override
  State<VeriGetirSayfasi> createState() => _VeriGetirSayfasiState();
}

class _VeriGetirSayfasiState extends State<VeriGetirSayfasi> {
  List<Map<String, dynamic>> veriler = [];
  bool yukleniyor = true;
  StreamSubscription<DatabaseEvent>? _dbSubscription;

  @override
  void initState() {
    super.initState();
    _startRealtimeListener();
  }

  void _startRealtimeListener() {
    final database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: 'https://quacheck-ad1d6-default-rtdb.europe-west1.firebasedatabase.app',
    );

    final ref = database.ref("quake/${widget.mac}");
    _dbSubscription = ref.onValue.listen((event) {
      final snapshot = event.snapshot;
      if (!mounted) return;

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        List<Map<String, dynamic>> geciciListe = [];

        data.forEach((key, value) {
          if (value is Map && value.containsKey('siddet') && value.containsKey('tarih')) {
            geciciListe.add({
              "siddet": value['siddet'],
              "tarih": value['tarih'],
              "key": key,
            });
          }
        });

        geciciListe.sort((a, b) {
          final tarihA = _parseTarih(a['tarih']);
          final tarihB = _parseTarih(b['tarih']);
          return tarihB.compareTo(tarihA);
        });

        setState(() {
          veriler = geciciListe;
          yukleniyor = false;
        });
      } else {
        setState(() {
          veriler = [];
          yukleniyor = false;
        });
      }
    }, onError: (error) {
      setState(() {
        yukleniyor = false;
      });
    });
  }

  DateTime _parseTarih(String tarih) {
    try {
      return DateFormat("d/M/yyyy HH:mm:ss").parse(tarih);
    } catch (e) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  void _grafikGoster() {
    if (veriler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gösterilecek veri yok!')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GrafikSayfasi(veriler: veriler),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Veriler",style: TextStyle(color:Colors.white)),
        elevation: 0,
        backgroundColor:Color(0xFF2C3E50)
        ,
        foregroundColor: accentColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.show_chart, color: Colors.white),
            tooltip: "Grafik Göster",
            onPressed: yukleniyor ? null : _grafikGoster,
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : veriler.isEmpty
          ? Center(
        child: Text(
          "Veri bulunamadı",
          style: TextStyle(color: Colors.grey[600], fontSize: 16),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        itemCount: veriler.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: Colors.blue[100]),
        itemBuilder: (context, index) {
          final veri = veriler[index];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              "Şiddet: ${veri['siddet']}",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Tarih: ${veri['tarih']}",
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
            // trailing: Icon(Icons.circle, color: accentColor, size: 12), // Bu satırı sil veya yorum satırı yap
            onTap: () {},
          );

        },
      ),
    );
  }
}
