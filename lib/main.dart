import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugas Location Services',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LocationPage(),
    );
  }
}

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  // =========================================================================
  // initState: Dipanggil otomatis saat widget pertama kali dibuat
  // Semua fungsi lokasi dijalankan di sini sesuai spesifikasi tugas
  // =========================================================================
  @override
  void initState() {
    super.initState();
    // Jalankan semua fitur lokasi saat aplikasi pertama kali dibuka
    _runAllLocationFeatures();
  }

  /// Fungsi utama yang menjalankan ketiga fitur lokasi secara berurutan
  Future<void> _runAllLocationFeatures() async {
    print('========================================');
    print('=== TUGAS LOCATION SERVICES FLUTTER ===');
    print('========================================\n');

    // Langkah 1: Cek dan minta izin lokasi terlebih dahulu
    bool hasPermission = await _checkAndRequestPermission();

    // Jika izin tidak diberikan, hentikan eksekusi
    if (!hasPermission) return;

    // Jalankan ketiga fitur secara berurutan
    await _featureA_getCurrentPosition();
    await _featureB_addressToCoordinate();
    await _featureC_coordinateToAddress();

    print('\n========================================');
    print('=== SEMUA FITUR SELESAI DIJALANKAN ===');
    print('========================================');
  }

  // =========================================================================
  // HANDLING PERMISSION LOKASI
  // Cek apakah location service aktif dan permission sudah diberikan
  // =========================================================================
  Future<bool> _checkAndRequestPermission() async {
    print('--- Mengecek Permission Lokasi ---');

    // Langkah 1: Cek apakah Location Service (GPS) aktif di perangkat
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location service mati, tampilkan pesan error
      print('[ERROR] Location Service tidak aktif!');
      print('[ERROR] Silakan aktifkan GPS/Location di pengaturan perangkat.');
      return false;
    }
    print('[OK] Location Service aktif.');

    // Langkah 2: Cek status permission lokasi saat ini
    LocationPermission permission = await Geolocator.checkPermission();

    // Langkah 3: Jika permission belum diberikan (denied), minta izin
    if (permission == LocationPermission.denied) {
      print('[INFO] Permission belum diberikan. Meminta izin...');
      permission = await Geolocator.requestPermission();

      // Jika user menolak izin setelah diminta
      if (permission == LocationPermission.denied) {
        print('[ERROR] Permission lokasi ditolak oleh user!');
        print('[ERROR] Aplikasi tidak dapat mengakses lokasi.');
        return false;
      }
    }

    // Langkah 4: Jika permission ditolak secara permanen (deniedForever)
    // User harus mengubah secara manual di pengaturan aplikasi
    if (permission == LocationPermission.deniedForever) {
      print('[ERROR] Permission lokasi ditolak secara permanen!');
      print('[ERROR] Buka Pengaturan > Aplikasi > Izin Lokasi untuk mengaktifkan.');
      return false;
    }

    // Permission sudah diberikan (whileInUse atau always)
    print('[OK] Permission lokasi diberikan: $permission\n');
    return true;
  }

  // =========================================================================
  // FITUR A: CURRENT POSITION
  // Menggunakan Geolocator.getCurrentPosition() untuk mendapatkan
  // koordinat GPS perangkat saat ini
  // =========================================================================
  Future<void> _featureA_getCurrentPosition() async {
    print('--- FITUR A: Current Position ---');

    try {
      // Mendapatkan posisi perangkat saat ini dengan akurasi tinggi
      // LocationAccuracy.high = menggunakan GPS untuk akurasi maksimal
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Cetak koordinat ke Debug Console
      print('Latitude: ${position.latitude}');
      print('Longitude: ${position.longitude}');
      print('--- Fitur A Selesai ---\n');
    } catch (e) {
      // Tangani error jika terjadi masalah saat mengambil lokasi
      print('[ERROR] Gagal mendapatkan posisi: $e');
    }
  }

  // =========================================================================
  // FITUR B: ADDRESS TO COORDINATE
  // Menggunakan locationFromAddress() dari package geocoding untuk
  // mengubah teks alamat menjadi koordinat latitude/longitude
  // =========================================================================
  Future<void> _featureB_addressToCoordinate() async {
    print('--- FITUR B: Address to Coordinate ---');

    // Alamat yang akan dikonversi menjadi koordinat
    String address = 'Telkom University, Bandung, Indonesia';
    print('Alamat: $address');

    try {
      // Konversi alamat ke koordinat
      // locationFromAddress() mengembalikan List<Location>
      // karena satu alamat bisa memiliki beberapa titik koordinat
      List<Location> locations = await locationFromAddress(address);

      // Ambil hasil pertama (paling relevan)
      if (locations.isNotEmpty) {
        Location location = locations.first;

        // Cetak koordinat ke Debug Console
        print('Latitude: ${location.latitude}');
        print('Longitude: ${location.longitude}');
      } else {
        print('[ERROR] Tidak ada koordinat ditemukan untuk alamat tersebut.');
      }

      print('--- Fitur B Selesai ---\n');
    } catch (e) {
      // Tangani error (misalnya: tidak ada koneksi internet)
      print('[ERROR] Gagal mengkonversi alamat: $e');
    }
  }

  // =========================================================================
  // FITUR C: COORDINATE TO ADDRESS
  // Menggunakan placemarkFromCoordinates() dari package geocoding untuk
  // mengubah koordinat latitude/longitude menjadi informasi alamat
  // =========================================================================
  Future<void> _featureC_coordinateToAddress() async {
    print('--- FITUR C: Coordinate to Address ---');

    // Koordinat yang akan dikonversi menjadi alamat
    double latitude = 52.2165157;
    double longitude = 6.9437819;
    print('Koordinat: $latitude, $longitude');

    try {
      // Konversi koordinat ke alamat (reverse geocoding)
      // placemarkFromCoordinates() mengembalikan List<Placemark>
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      // Ambil hasil pertama (paling relevan)
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        // Cetak detail alamat ke Debug Console
        print('Street: ${place.street}');
        print('City: ${place.locality}');
        print('Country: ${place.country}');
      } else {
        print('[ERROR] Tidak ada alamat ditemukan untuk koordinat tersebut.');
      }

      print('--- Fitur C Selesai ---\n');
    } catch (e) {
      // Tangani error (misalnya: tidak ada koneksi internet)
      print('[ERROR] Gagal mengkonversi koordinat: $e');
    }
  }

  // =========================================================================
  // BUILD: Tampilan UI sederhana (fokus tugas ada di Debug Console)
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Location Services'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on, size: 80, color: Colors.blue),
              SizedBox(height: 20),
              Text(
                'Location Services',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Aplikasi sedang berjalan.\nLihat output di Debug Console.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              SizedBox(height: 20),
              Text(
                'Fitur:\n'
                '✅ A. Current Position\n'
                '✅ B. Address to Coordinate\n'
                '✅ C. Coordinate to Address',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
