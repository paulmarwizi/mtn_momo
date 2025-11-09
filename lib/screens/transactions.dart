import 'package:flutter/material.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';

class MyTransactionsScreen extends StatelessWidget {
  const MyTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbar(
        title: AppStrings.transactionHistory,
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.notifications_none)),
          Padding(
            padding: const EdgeInsets.only(left: 4.0, right: 16),
            child: CircleAvatar(radius: 20, backgroundColor: Colors.amber),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                height: 60,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _customTextButtonForTheSort(
                        title: AppStrings.allText,
                        onPressed: () {},
                      ),
                      _customTextButtonForTheSort(
                        title: AppStrings.sentText,
                        onPressed: () {},
                      ),
                      _customTextButtonForTheSort(
                        title: AppStrings.sentText,
                        onPressed: () {},
                      ),
                      _customTextButtonForTheSort(
                        title: AppStrings.receivedText,
                        onPressed: () {},
                      ),
                      _customTextButtonForTheSort(
                        title: AppStrings.sortText,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: 12,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4,
                ),
                child: SizedBox(
                  height: 95,
                  child: Card(
                    child: ListTile(
                      leading: CustomCircleAvatar(
                        child: Icon(Icons.outbound_outlined),
                      ),
                      title: _customTextForTheListTile(
                        title: 'Sent',
                        color: Colors.black54,
                        fontWeight: FontWeight.w700,
                      ),
                      trailing: Column(
                        children: [
                          _customTextForTheListTile(title: '-\$75.00'),
                          _customCardForTheListTile(title: 'Failed'),
                        ],
                      ),
                      subtitle: Text('October 26, 2025'),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      //bottomNavigationBar: CustomBottomNavigationBar(currentIndex: currentIndex, onTap: onTap),
    );
  }

  Widget _customTextForTheListTile({
    required String title,
    Color color = Colors.red,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return Text(
      title,
      style: TextStyle(fontSize: 16, fontWeight: fontWeight, color: color),
    );
  }

  Widget _customCardForTheListTile({required String title}) {
    return Card(
      color: Colors.red,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Text(title, style: TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _customTextButtonForTheSort({
    required String title,
    required VoidCallback onPressed,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.black54),
        ),
      ),
      child: Text(title, style: TextStyle(color: Colors.black38)),
    );
  }
}
