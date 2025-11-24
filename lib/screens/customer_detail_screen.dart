import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../utils/constants.dart';

class CustomerDetailScreen extends StatelessWidget {
  final Customer customer;

  const CustomerDetailScreen({required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  image: customer.imagePath != null
                      ? DecorationImage(
                          image: NetworkImage("${ApiConstants.imageBaseLink}${customer.imagePath}"),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: customer.imagePath == null 
                  ? Icon(Icons.person, size: 80, color: Colors.grey) 
                  : null,
              ),
            ),
            SizedBox(height: 20),
            _buildDetailRow("Name", customer.name),
            _buildDetailRow("Address", customer.address),
            _buildDetailRow("Contact", customer.contact),
            _buildDetailRow("Balance", "\$${customer.balance}"),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80, 
            child: Text("$label:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]))
          ),
          Expanded(child: Text(value, style: TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}