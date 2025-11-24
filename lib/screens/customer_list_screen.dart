import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/customer_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  @override
  _CustomerListScreenState createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token != null) {
        Provider.of<CustomerProvider>(
          context,
          listen: false,
        ).fetchCustomers(token, isRefresh: true);
      }
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        final token = Provider.of<AuthProvider>(context, listen: false).token;
        if (token != null) {
          Provider.of<CustomerProvider>(
            context,
            listen: false,
          ).fetchCustomers(token);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Customers")),
      body: Consumer<CustomerProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.customers.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage.isNotEmpty && provider.customers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  provider.errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (provider.customers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("No Customers Found"),
                  TextButton(
                    onPressed: () {
                      final token = Provider.of<AuthProvider>(
                        context,
                        listen: false,
                      ).token;
                      if (token != null) {
                        provider.fetchCustomers(token, isRefresh: true);
                      }
                    },
                    child: Text("Retry"),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            itemCount: provider.customers.length + (provider.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == provider.customers.length) {
                return Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final customer = provider.customers[index];
              return Card(
                elevation: 2,
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey[200],
                    backgroundImage: customer.imagePath != null
                        ? NetworkImage(
                            "${ApiConstants.imageBaseLink}${customer.imagePath}",
                          )
                        : null,
                    child: customer.imagePath == null
                        ? Icon(Icons.person, color: Colors.grey)
                        : null,
                  ),
                  title: Text(
                    customer.name,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(customer.address),
                  trailing: Text(
                    "\$${customer.balance}",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CustomerDetailScreen(customer: customer),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
