import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quacheck/deprem_verisi.dart';


class CihazEkleSayfasi extends StatefulWidget {
  const CihazEkleSayfasi({Key? key}) : super(key: key);

  @override
  State<CihazEkleSayfasi> createState() => _CihazEkleSayfasiState();
}

class _CihazEkleSayfasiState extends State<CihazEkleSayfasi> {
  final TextEditingController _macController = TextEditingController();
  final TextEditingController _aliasController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _hataMesaji;
  bool _kaydediliyor = false;

  // Örnek koyu mavi tonu:
  final Color primaryBlue = const Color(0xFF1565C0); // Blue 800
  final Color lightBlueBg = Colors.blue.shade50;    // Çok açık mavi arka plan

  Future<void> _cihazKaydet() async {
    final macAdres = _macController.text.trim().replaceAll(":", "_");
    final alias = _aliasController.text.trim();
    final uid = _auth.currentUser?.uid;

    if (macAdres.isEmpty || alias.isEmpty || uid == null) {
      setState(() {
        _hataMesaji = "MAC adresi ve cihaz adı boş olamaz.";
      });
      return;
    }

    setState(() {
      _kaydediliyor = true;
      _hataMesaji = null;
    });

    try {
      final cihazRef = _firestore.collection("devices").doc(macAdres);
      final cihazDoc = await cihazRef.get();

      if (cihazDoc.exists && cihazDoc.data()?["userId"] != null) {
        setState(() {
          _hataMesaji = "Bu cihaz başka bir kullanıcıya ait.";
          _kaydediliyor = false;
        });
        return;
      }

      final cihazData = {
        "userId": uid,
        "registeredAt": FieldValue.serverTimestamp(),
        "alias": alias,
        "mac": macAdres,
        "active": true,
      };

      // 1. devices koleksiyonuna kaydet
      await cihazRef.set(cihazData, SetOptions(merge: true));

      // 2. users/{uid}/devices alt koleksiyonuna kaydet
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("devices")
          .doc(macAdres)
          .set({
        "alias": alias,
        "mac": macAdres,
        "registeredAt": FieldValue.serverTimestamp(),
      });

      setState(() {
        _kaydediliyor = false;
        _macController.clear();
        _aliasController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cihaz başarıyla eklendi.")),
      );
    } catch (e) {
      setState(() {
        _hataMesaji = "Bir hata oluştu: $e";
        _kaydediliyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _auth.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cihaz Ekle", style: TextStyle(color: Colors.white,fontSize: 26),),
        backgroundColor:Color(0xFF2C3E50)
        ,
        elevation: 2,
        centerTitle: true,
        shadowColor: Colors.black45,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "MAC Adresi",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50)
                ,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _macController,
              decoration: InputDecoration(
                hintText: "Örn: 00:1A:7D:DA:71:13",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryBlue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryBlue, width: 2),
                ),
                filled: true,
                fillColor: lightBlueBg,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 24),

            Text(
              "Cihaz Takma Adı",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50)
                ,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _aliasController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryBlue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryBlue, width: 2),
                ),
                filled: true,
                fillColor: lightBlueBg,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _kaydediliyor ? null : _cihazKaydet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2C3E50)

                  ,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                child: _kaydediliyor
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Cihazı Kaydet",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 16),
            if (_hataMesaji != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _hataMesaji!,
                  style: const TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.w600),
                ),
              ),

            const Divider(height: 40, thickness: 1.5),

            Text(
              "Cihazlarım",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50)
                ,
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              child: uid == null
                  ? const Center(
                child: Text(
                  "Lütfen giriş yapınız.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  : StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("devices")
                    .where("userId", isEqualTo: uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text("Veriler alınamadı."));
                  }

                  final cihazlar = snapshot.data?.docs ?? [];

                  if (cihazlar.isEmpty) {
                    return const Center(
                      child: Text(
                        "Henüz hiç cihaz eklemediniz.",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: cihazlar.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final cihaz = cihazlar[index];
                      final alias = cihaz["alias"] ?? "Cihaz";
                      final mac = cihaz["mac"] ?? "Bilinmiyor";

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                        shadowColor: primaryBlue.withOpacity(0.2),

                        child: ListTile(
                          contentPadding:
                          const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          title: Text(
                            alias,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            "MAC: $mac",
                            style: const TextStyle(color: Colors.black54),
                          ),
                          trailing: Icon(Icons.device_hub, color: primaryBlue),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VeriGetirSayfasi(mac: mac),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
