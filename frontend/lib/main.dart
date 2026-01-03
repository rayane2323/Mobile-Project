import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/add': (context) => const AddItemPage(),
      },
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List items = [];
  bool loading = true;
  String currentStatus = 'lost';

  final String baseUrl = 'https://mobile-backend-i91u.onrender.com/items';

  @override
  void initState() {
    super.initState();
    fetchItems('lost');
  }

  Future<void> fetchItems(String status) async {
    setState(() {
      loading = true;
      currentStatus = status;
    });

    final response =
        await http.get(Uri.parse('$baseUrl?status=$status'));

    if (response.statusCode == 200) {
      setState(() {
        items = json.decode(response.body);
        loading = false;
      });
    } else {
      loading = false;
    }
  }

  // DELETE 
  Future<void> deleteItem(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
    );

    if (response.statusCode == 200) {
      fetchItems(currentStatus);
    }
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await deleteItem(id);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lost & Found')),
      body: Column(
        children: [
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => fetchItems('lost'),
                child: const Text('Lost Items'),
              ),
              ElevatedButton(
                onPressed: () => fetchItems('found'),
                child: const Text('Found Items'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/add');
                  fetchItems(currentStatus);
                },
                child: const Text('Add Item'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Image.network(
                              item['image_url'] ??
                                  'https://picsum.photos/200',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item['title'],
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            confirmDelete(item['id']);
                                          },
                                        ),
                                      ],
                                    ),

                                    Text('📍 ${item['location']}'),

                                    const SizedBox(height: 4),

                                    Text(
                                      item['description'] ?? '',
                                      maxLines: 2,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Colors.grey),
                                    ),

                                    const SizedBox(height: 6),

                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4),
                                      decoration: BoxDecoration(
                                        color: item['status'] ==
                                                'lost'
                                            ? Colors.red
                                            : Colors.green,
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item['status']
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

//ADD ITEM PAGE

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageController = TextEditingController();

  String status = 'lost';

  final String baseUrl = 'https://mobile-backend-i91u.onrender.com/items';

  Future<void> submitItem() async {
    await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'title': titleController.text,
        'location': locationController.text,
        'description': descriptionController.text,
        'status': status,
        'image_url': imageController.text,
      }),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration:
                  const InputDecoration(labelText: 'Item Title'),
            ),
            TextField(
              controller: locationController,
              decoration:
                  const InputDecoration(labelText: 'Location'),
            ),
            TextField(
              controller: descriptionController,
              decoration:
                  const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: imageController,
              decoration:
                  const InputDecoration(labelText: 'Image URL'),
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: status,
              items: const [
                DropdownMenuItem(
                    value: 'lost', child: Text('Lost')),
                DropdownMenuItem(
                    value: 'found', child: Text('Found')),
              ],
              onChanged: (value) {
                setState(() {
                  status = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitItem,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
