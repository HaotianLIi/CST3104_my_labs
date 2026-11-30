import 'package:flutter/material.dart';
import 'package:my_labs/database/database.dart';
import 'package:my_labs/database/shopping_item.dart';
import 'package:my_labs/database/shopping_item_dao.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  // Lab7: the list now holds ShoppingItem objects instead of Strings.
  List<ShoppingItem> items = [];

  // Lab7: DAO object, set in initState() once the database is open.
  late ShoppingItemDAO myDAO;
  // Lab8: add item for tapping interaction, default null when nothing is selected
  ShoppingItem? selectedItem;

  @override
  void initState() {
    super.initState();

    // Lab7: open the database and load the items saved last time.
    $FloorAppDatabase.databaseBuilder('app_database.db').build().then((database) {
      // get the database DAO object
      myDAO = database.shoppingItemDao;
      myDAO.getAllItems().then((listOfItems) {
        // add the items from the database
        setState(() {
          items.clear();
          items.addAll(listOfItems);
        });
      });
    });
  }

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void addItem() {
    if (_itemController.text.isEmpty || _quantityController.text.isEmpty) return;

    setState(() {
      // Lab7: create the item with a new id, save it in the database, then show it.
      var newItem = ShoppingItem(ShoppingItem.ID++, _itemController.text, _quantityController.text);
      myDAO.insertItem(newItem);
      items.add(newItem);
    });

    _itemController.clear();
    _quantityController.clear();
  }

  void showDeleteDialog(int rowNum) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text('Do you want to delete ${items[rowNum].name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                // Lab7: remove from the database first, then from the list.
                myDAO.deleteItem(items[rowNum]);
                items.removeAt(rowNum);
              });
              Navigator.pop(context);
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  Widget listPage() {
    return Column(children: [
      Row(children: [
        Expanded(
          child: TextField(
            controller: _itemController,
            decoration: const InputDecoration(hintText: 'Type the item here'),
          ),
        ),
        Expanded(
          child: TextField(
            controller: _quantityController,
            decoration: const InputDecoration(hintText: 'Type the quantity here'),
          ),
        ),
        ElevatedButton(onPressed: addItem, child: const Text('Add')),
      ]),
      Expanded(
        child: items.isEmpty
            ? const Text('There are no items in the list')
            : ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, rowNum) {
            return GestureDetector(
              onTap:(){
                setState((){
                  selectedItem = items[rowNum];
                });
              },
              // onLongPress: () => showDeleteDialog(rowNum),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Lab7: the row now reads from the ShoppingItem object.
                  Text('${rowNum + 1}: ${items[rowNum].name}'),
                  Text('quantity: ${items[rowNum].quantity}'),
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget detailsPage(){
    if (selectedItem == null){
      return const Text('Select an item to see its details');
    }
    return Column(children: [
      Text('Name: ${selectedItem!.name}'),
      Text('Quantity: ${selectedItem!.quantity}'),
      Text('Database id: ${selectedItem!.id}'),
      // new ↓
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(onPressed: deleteItem, child: const Text('Delete')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                selectedItem = null;
              });
            },
            child: const Text('Close'),
          ),
        ],
      ),
      // new ↑
    ]);
  }

  // delete selected item from database and the list
  void deleteItem(){
    setState(() {
      myDAO.deleteItem(selectedItem!);
      items.remove(selectedItem);
      selectedItem = null;
    });
  }

  // list and details side by side on tablet, one at a time on a phone
  Widget reactiveLayout(){
    var size = MediaQuery.sizeOf(context);
    var width = size.width;
    var height = size.height;

    if((width > height) && (width > 720)){
      return Row(children: [
        Expanded(flex: 2, child: listPage()),
        Expanded(flex: 1, child: detailsPage()),
      ]);
    } else {
      if (selectedItem == null) {
        return listPage();
      } else {
        return detailsPage();
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List')),
      body: reactiveLayout(),
    );
  }
}