import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list_app/data/categories.dart';
// import 'package:shopping_list_app/model/category.dart';
import 'package:shopping_list_app/model/grocery_item.dart';
import 'package:shopping_list_app/widgets/new_item.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => GroceryListState();
}

class GroceryListState extends State<GroceryList> {
  List<GroceryItem> _groceryItems = [];
  var _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    final url = Uri.https(
      'flutter-prep-788b8-default-rtdb.firebaseio.com',
      'shopping-list.json',
    );

    try {
      final respose = await http.get(url);
      if (respose.statusCode >= 400) {
        setState(() {
          _error = 'Failed to fetch data. Please try again later.';
        });
      }

      if (respose.body == "null") {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final Map<String, dynamic> listData = json.decode(respose.body);

      final List<GroceryItem> loadedItems = [];

      for (final item in listData.entries) {
        final category = categories.entries
            .firstWhere(
              (catItem) => catItem.value.title == item.value['category'],
            )
            .value;
        loadedItems.add(
          GroceryItem(
            id: item.key,
            name: item.value['name'],
            quantity: item.value['quantity'],
            category: category,
          ),
        );
      }

      setState(() {
        _groceryItems = loadedItems;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Something went wrong! Please try again later.';
      });
    }
  }

  void _addItem() async {
    final newItem = await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItem()));

    if (newItem == null) {
      return;
    } else {
      setState(() {
        _groceryItems.add(newItem);
      });
    }
  }

  void removeItem(GroceryItem item) async {
    final index = _groceryItems.indexOf(item);
    setState(() {
      _groceryItems.remove(item);
    });
    final url = Uri.https(
      'flutter-prep-788b8-default-rtdb.firebaseio.com',
      'shopping-list/${item.id}.json',
    );
    final respose = await http.delete(url);

    if (respose.statusCode >= 400) {
      setState(() {
        //show error message
        ScaffoldMessenger(child: Text('Something went wrong.Item not deleted'));
        _groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(child: Text('No Items added Yet'));

    if (_isLoading) {
      content = const Center(child: CircularProgressIndicator());
    }

    if (_groceryItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: _groceryItems.length,
        itemBuilder: (context, index) => Dismissible(
          onDismissed: (direction) {
            removeItem(_groceryItems[index]);
          },
          key: ValueKey(_groceryItems[index].id),
          background: Container(color: Colors.red),
          child: ListTile(
            leading: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _groceryItems[index].category.color,
              ),
            ),
            title: Text(_groceryItems[index].name),
            trailing: Text(_groceryItems[index].quantity.toString()),
          ),
        ),
      );
    }

    if (_error != null) {
      content = Center(child: Text(_error!));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Groceries'),
        actions: [IconButton(onPressed: _addItem, icon: Icon(Icons.add))],
      ),
      body: content,
    );
  }
}

//With future builder -- not fully optimised so commented out

//

//WITH FUTURE BUILDER

// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:shopping_list_app/data/categories.dart';
// // import 'package:shopping_list_app/model/category.dart';
// import 'package:shopping_list_app/model/grocery_item.dart';
// import 'package:shopping_list_app/widgets/new_item.dart';
// import 'package:http/http.dart' as http;

// class GroceryList extends StatefulWidget {
//   const GroceryList({super.key});

//   @override
//   State<GroceryList> createState() => GroceryListState();
// }

// class GroceryListState extends State<GroceryList> {
//   List<GroceryItem> _groceryItems = [];
//   late Future<List<GroceryItem>> _loadedItems;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _loadedItems = _loadItems();
//   }

//   Future<List<GroceryItem>> _loadItems() async {
//     final url = Uri.https(
//       'flutter-prep-788b8-default-rtdb.firebaseio.com',
//       'shopping-list.json',
//     );

//     final respose = await http.get(url);
//     if (respose.statusCode >= 400) {
//       throw Exception('Failed to fetch grocery itesms. Please try again!');
//     }

//     if (respose.body == "null") {
//       return [];
//     }

//     final Map<String, dynamic> listData = json.decode(respose.body);

//     final List<GroceryItem> loadedItems = [];

//     for (final item in listData.entries) {
//       final category = categories.entries
//           .firstWhere(
//             (catItem) => catItem.value.title == item.value['category'],
//           )
//           .value;
//       loadedItems.add(
//         GroceryItem(
//           id: item.key,
//           name: item.value['name'],
//           quantity: item.value['quantity'],
//           category: category,
//         ),
//       );
//     }

//     return loadedItems;
//   }

//   void _addItem() async {
//     final newItem = await Navigator.of(
//       context,
//     ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItem()));

//     if (newItem == null) {
//       return;
//     } else {
//       setState(() {
//         _groceryItems.add(newItem);
//       });
//     }
//   }

//   void removeItem(GroceryItem item) async {
//     final index = _groceryItems.indexOf(item);
//     setState(() {
//       _groceryItems.remove(item);
//     });
//     final url = Uri.https(
//       'flutter-prep-788b8-default-rtdb.firebaseio.com',
//       'shopping-list/${item.id}.json',
//     );
//     final respose = await http.delete(url);

//     if (respose.statusCode >= 400) {
//       setState(() {
//         //show error message
//         ScaffoldMessenger(child: Text('Something went wrong.Item not deleted'));
//         _groceryItems.insert(index, item);
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Your Groceries'),
//         actions: [IconButton(onPressed: _addItem, icon: Icon(Icons.add))],
//       ),
//       body: FutureBuilder(
//         future: _loadedItems,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (snapshot.hasError) {
//             return Center(child: Text(snapshot.error.toString()));
//           }

//           if (snapshot.data!.isEmpty) {
//             return const Center(child: Text('No Items added Yet'));
//           }

//           return ListView.builder(
//             itemCount: snapshot.data!.length,
//             itemBuilder: (context, index) => Dismissible(
//               onDismissed: (direction) {
//                 removeItem(snapshot.data![index]);
//               },
//               key: ValueKey(snapshot.data![index].id),
//               background: Container(color: Colors.red),
//               child: ListTile(
//                 leading: Container(
//                   width: 24,
//                   height: 24,
//                   decoration: BoxDecoration(
//                     color: snapshot.data![index].category.color,
//                   ),
//                 ),
//                 title: Text(snapshot.data![index].name),
//                 trailing: Text(snapshot.data![index].quantity.toString()),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//}
