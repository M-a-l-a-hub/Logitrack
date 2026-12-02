import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

const apiBaseUrl = String.fromEnvironment('LOGITRACK_API_URL', defaultValue: 'https://logitrack-api-db74.onrender.com');
const courierName = String.fromEnvironment('COURIER_NAME', defaultValue: 'Livreur');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScanQueue.instance.database;
  runApp(const LogiTrackCourierApp());
}

class ScanQueue {
  ScanQueue._();
  static final instance = ScanQueue._();
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(p.join(root, 'logitrack_offline.db'), version: 1,
      onCreate: (db, version) async => db.execute('''
        CREATE TABLE scan_queue (id TEXT PRIMARY KEY, tracking_code TEXT NOT NULL,
        courier_name TEXT NOT NULL, event_type TEXT NOT NULL, scanned_at TEXT NOT NULL)
      '''));
    return _db!;
  }
  Future<void> add(String code) async {
    await (await database).insert('scan_queue', {
      'id': const Uuid().v4(), 'tracking_code': code.trim(), 'courier_name': courierName,
      'event_type': 'parcel_scanned', 'scanned_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
  Future<List<Map<String,Object?>>> pending() async => (await database).query('scan_queue', orderBy: 'scanned_at ASC');
  Future<int> count() async => Sqflite.firstIntValue(await (await database).rawQuery('SELECT COUNT(*) FROM scan_queue')) ?? 0;
  Future<int> sync() async {
    final db = await database;
    final rows = await pending();
    if (rows.isEmpty) return 0;
    final response = await http.post(Uri.parse('$apiBaseUrl/api/v1/scans'),
      headers: {'Content-Type':'application/json'},
      body: jsonEncode({'events': rows.map((row) => {
        'id':row['id'],'tracking_code':row['tracking_code'],'courier_name':row['courier_name'],
        'event_type':row['event_type'],'scanned_at':row['scanned_at'],
      }).toList()})).timeout(const Duration(seconds:20));
    if (response.statusCode != 202) throw Exception('Synchronisation refusée (${response.statusCode})');
    final result = jsonDecode(response.body) as Map<String,dynamic>;
    if ((result['unknown_tracking_codes'] as int? ?? 0) > 0) throw Exception('Code(s) de colis inconnu(s). Vérifiez les références.');
    await db.delete('scan_queue', where:'id IN (${List.filled(rows.length, '?').join(',')})', whereArgs:rows.map((r)=>r['id']).toList());
    return result['accepted'] as int? ?? 0;
  }
}

class LogiTrackCourierApp extends StatelessWidget {
  const LogiTrackCourierApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title:'LogiTrack Livreur', debugShowCheckedModeBanner:false,
    theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF2864D7)),useMaterial3:true,scaffoldBackgroundColor:const Color(0xFFF6F8FB)),
    home:const CourierHome());
}

class CourierHome extends StatefulWidget {
  const CourierHome({super.key});
  @override State<CourierHome> createState()=>_CourierHomeState();
}
class _CourierHomeState extends State<CourierHome> {
  int queued=0; bool syncing=false; bool scannerOpen=false; String message='Prêt à scanner les colis';
  @override void initState(){super.initState();_refreshCount();}
  Future<void> _refreshCount() async {final n=await ScanQueue.instance.count();if(mounted)setState(()=>queued=n);}
  Future<void> _saveScan(String raw) async {
    final code=raw.trim();if(code.isEmpty)return;
    await ScanQueue.instance.add(code);await _refreshCount();
    if(mounted)setState(()=>message='Colis $code enregistré sur cet appareil.');
    await _sync();
  }
  Future<void> _sync() async {
    if(syncing)return;setState(()=>syncing=true);
    try{final sent=await ScanQueue.instance.sync();await _refreshCount();if(mounted)setState(()=>message=sent>0?'$sent scan(s) synchronisé(s).':'Aucun scan en attente.');}
    catch(e){if(mounted)setState(()=>message='Mode hors connexion : $e');}
    finally{if(mounted)setState(()=>syncing=false);}
  }
  Future<void> _openScanner() async {
    if(scannerOpen)return;scannerOpen=true;
    await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>ScanScreen(onCode:_saveScan)));
    scannerOpen=false;_refreshCount();
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('LogiTrack'),actions:[IconButton(onPressed:syncing?null:_sync,icon:const Icon(Icons.sync))]),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      const Text('Espace livreur',style:TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
      const SizedBox(height:6),const Text('Scannez les colis et synchronisez vos opérations.'),
      const SizedBox(height:22),
      Card(child:Padding(padding:const EdgeInsets.all(20),child:Row(children:[
        const Icon(Icons.cloud_upload_outlined,size:32),const SizedBox(width:16),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Scans en attente',style:TextStyle(color:Colors.black54)),
          Text('$queued',style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold))])),
        if(syncing)const CircularProgressIndicator() else IconButton(onPressed:_sync,icon:const Icon(Icons.sync))]))),
      const SizedBox(height:18),
      FilledButton.icon(onPressed:_openScanner,icon:const Icon(Icons.qr_code_scanner),label:const Padding(padding:EdgeInsets.all(14),child:Text('Scanner un colis'))),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:syncing?null:_sync,icon:const Icon(Icons.cloud_sync),label:const Padding(padding:EdgeInsets.all(12),child:Text('Synchroniser les scans'))),
      const SizedBox(height:18),Card(child:Padding(padding:const EdgeInsets.all(16),child:Text(message))),
      const SizedBox(height:16),
      const Text('Les scans sont enregistrés localement avant tout envoi réseau. Ils sont synchronisés lorsque la connexion revient. Les identifiants uniques évitent les doublons lors des renvois.',style:TextStyle(color:Colors.black54,height:1.5)),
    ]));
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key,required this.onCode});
  final Future<void> Function(String) onCode;
  @override State<ScanScreen> createState()=>_ScanScreenState();
}
class _ScanScreenState extends State<ScanScreen> {
  bool handled=false;
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Scanner un colis')),
    body:MobileScanner(onDetect:(capture) async {
      if(handled)return;
      final code=capture.barcodes.isNotEmpty ? capture.barcodes.first.rawValue : null;
      if(code==null||code.isEmpty)return;
      handled=true;await widget.onCode(code);
      if(mounted)Navigator.of(context).pop();
    }));
}
