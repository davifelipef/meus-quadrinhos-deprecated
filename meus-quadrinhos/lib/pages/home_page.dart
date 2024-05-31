// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:meus_quadrinhos/widgets/drawer.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'detail_page.dart';
//import 'package:html/parser.dart';
//import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {

  static const String routeName = "/home";

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // Creates the controller of the comic collection title
  final TextEditingController _collectionController = TextEditingController();
  // Creates the controller of the comic collection description
  final TextEditingController _descriptionController = TextEditingController();
  // Creates the controller of the search bar
  final TextEditingController _searchController = TextEditingController();

  late Map<int, String> comicsMap = {};

  Set<int> fetchedComicKeys = {};

  List<Map<String, dynamic>> _items = [];

  // Creates the list of the filtered items
  List<Map<String, dynamic>> _filteredItems = [];

  var comicList = [];

  final _comicsBox = Hive.box("comics_box");

  @override
  void initState() {
    super.initState();
    // startup print checks
    print("Starting comics: $_comicsBox");
    print("Starting comicList: $comicList");
    print("Starting comicsMap: $comicsMap");
    _refreshItems();
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _collectionController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _refreshItems() {
    final data = _comicsBox.keys.map((key) {
      final item = _comicsBox.get(key);
      return {
        "key": key,
        "comic": item["comic"],
        "description": item["description"]
      };
    }).toList();

    // Sort the list based on the "comic" field
    data.sort((a, b) => (a["comic"] as String).compareTo(b["comic"] as String));

    setState(() {
      _items = data.toList();
      _filteredItems = _items;
    });
    
  }

  // Creates the filter items by description logic
  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = _items.where((item) {
        final comic = item["comic"].toLowerCase();
        final description = item["description"].toLowerCase();
        return comic.contains(query) || description.contains(query);
      }).toList();
    });
  }

  // Create new item
  Future<void> _createItem(Map<String, dynamic> newItem) async {
    await _comicsBox.add(newItem);
    _refreshItems(); // Updates the UI
  }

  // Update an existing item
  Future<void> _updateItem(int itemKey, Map<String, dynamic> item) async {
    await _comicsBox.put(itemKey, item);
    _refreshItems(); // Updates the UI
  }

  // Delete an existing item
  Future<void> _deleteItem(int itemKey) async {
    comicsMap.remove(itemKey);
    print("$itemKey removed from the comicsMap");
    print("Current comicsMap: $comicList"); 

    // Get the ticker associated with the itemKey being deleted
    final item = _items.firstWhere((element) => element["key"] == itemKey);
    final tickerToDelete = item["comic"];

    await _comicsBox.delete(itemKey);
    print("$itemKey removed from the comics box");  
    print("Current comis box: $comicList");   

    // Remove the ticker from comicList
    comicList.remove(tickerToDelete);
    print("$itemKey removed from the comic list");
    print("Current comic list: $comicList");    

    _refreshItems(); // Updates the UI
    _deletedItemMessage();
  }

  // Message to inform an item was deleted
  Future<void> _deletedItemMessage() async {
    // Show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Item deletado da lista."),
        )
    );
  }
      
    
  // Creates the dialog to add new tickers to the ticker list
  void _showForm(BuildContext ctx, int? itemKey) async {
    
    if (itemKey != null) {
      final existingItem = 
      _items.firstWhere((element) => element["key"] == itemKey);
      _collectionController.text = existingItem["comic"];
      _descriptionController.text = existingItem["description"];
    } else {
      //Clear the text fields
      _collectionController.text = "";
      _descriptionController.text = "";
    }
    
    showModalBottomSheet(
      context: ctx, 
      builder: (_) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          top: 15,
          left: 15,
          right: 15
        ),
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              TextField(
                controller: _collectionController,
                decoration: const InputDecoration(
                  hintText: "Nome da coleção"
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  hintText: "Descrição da coleção"
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                onPressed: () async {
                  if (itemKey == null) {
                    _createItem({
                      "comic": _collectionController.text,
                      "description": _descriptionController.text,
                    });
                  }
                  if (itemKey != null) {
                    _updateItem(itemKey, {
                      "comic": _collectionController.text.trim(),
                      "description": _descriptionController.text.trim()
                    });
                  }
                  //Clear the text fields
                  _collectionController.text = "";
                  _descriptionController.text = "";
                  // Closes the modal window
                  Navigator.of(context).pop(); 
                }, 
                child: const Text("Salvar"),
              ),
            ],
            ),
        ),
        ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Meus Quadrinhos",
          style: TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white)
      ),
      
      // Page body
      drawer: const MyDrawer(),
      body: Column(
        children: [
          SizedBox(
            width: 470,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: "Pesquisar seus quadrinhos",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24.0))
                  ),
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),

          // Divider to separate the app bar from the page content
          //const Divider(),

          // This is the gridview approach
          Expanded(
            child: GridView.builder(
              primary: false,
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _filteredItems.length,
              itemBuilder: (_, index) {
                final currentItem = _filteredItems[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(item: currentItem),
                      ),
                    );
                  },
                  child: Card(
                    color: Colors.blue.shade100,
                    margin: const EdgeInsets.all(5),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentItem["comic"] ?? "Erro ao retornar o quadrinho",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            currentItem["description"] ?? "",
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: <Widget>[
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _showForm(
                                  context,
                                  currentItem["key"],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _deleteItem(
                                  currentItem["key"],
                                ),
                              ),
                            ],
                      ),]
                    ),
                  ),
                )
                );
              }),
          )],
          ),
      // Creates the floating button to add new comic collections
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, null),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      )
    );
  }
}