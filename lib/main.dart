
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const ZhiwarApp());
}

class ZhiwarApp extends StatelessWidget {
  const ZhiwarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ژیوار متره',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B58),
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const HomePage(),
    );
  }
}

class MaterialItem {
  String name;
  String unit;
  double coefficient;
  double price;

  MaterialItem({
    required this.name,
    required this.unit,
    required this.coefficient,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'unit': unit,
    'coefficient': coefficient,
    'price': price,
  };

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      name: json['name'],
      unit: json['unit'],
      coefficient: (json['coefficient'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
    );
  }
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController projectController = TextEditingController();
  final TextEditingController areaController = TextEditingController();

  List<MaterialItem> materials = [];
  String projectName = '';
  double area = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('materials');
    if (saved != null) {
      final List data = jsonDecode(saved);
      materials = data
          .map((item) => MaterialItem.fromJson(item))
          .toList();
    } else {
      materials = [
        MaterialItem(
          name: 'میلگرد',
          unit: 'کیلوگرم',
          coefficient: 50,
          price: 0,
        ),
        MaterialItem(
          name: 'بتن',
          unit: 'متر مکعب',
          coefficient: 0.35,
          price: 0,
        ),
        MaterialItem(
          name: 'سیمان',
          unit: 'کیسه',
          coefficient: 4,
          price: 0,
        ),
      ];
    }
    setState(() {
      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'materials',
      jsonEncode(materials.map((e) => e.toJson()).toList()),
    );
  }

  double get totalCost {
    return materials.fold(
      0,
      (sum, item) => sum + area * item.coefficient * item.price,
    );
  }

  void addMaterial() {
    final name = TextEditingController();
    final unit = TextEditingController(text: 'عدد');
    final coefficient = TextEditingController();
    final price = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن قلم جدید'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'نام قلم'),
              ),
              TextField(
                controller: unit,
                decoration: const InputDecoration(labelText: 'واحد'),
              ),
              TextField(
                controller: coefficient,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'ضریب مصرف در هر متر مربع',
                ),
              ),
              TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'قیمت واحد به تومان',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              setState(() {
                materials.add(
                  MaterialItem(
                    name: name.text.trim(),
                    unit: unit.text.trim(),
                    coefficient:
                        double.tryParse(coefficient.text) ?? 0,
                    price: double.tryParse(price.text) ?? 0,
                  ),
                );
              });
              await saveData();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('ثبت'),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ژیوار متره'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addMaterial,
        icon: const Icon(Icons.add),
        label: const Text('افزودن قلم'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'متره و برآورد ساختمان',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: projectController,
              decoration: const InputDecoration(
                labelText: 'نام پروژه',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.apartment),
              ),
              onChanged: (value) {
                projectName = value;
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: areaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'مساحت ساختمان (متر مربع)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.square_foot),
              ),
              onChanged: (value) {
                setState(() {
                  area = double.tryParse(value) ?? 0;
                });
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'فهرست مصالح و ضرایب مصرف',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...materials.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final quantity = area * item.coefficient;
              final cost = quantity * item.price;

              return Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    'ضریب: ${item.coefficient} ${item.unit}/متر مربع\n'
                    'مقدار کل: ${quantity.toStringAsFixed(2)} ${item.unit}\n'
                    'قیمت کل: ${cost.toStringAsFixed(0)} تومان',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() {
                        materials.removeAt(index);
                      });
                      await saveData();
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Text(
                      'جمع کل برآورد مصالح',
                      style: TextStyle(fontSize: 17),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${totalCost.toStringAsFixed(0)} تومان',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }
}
