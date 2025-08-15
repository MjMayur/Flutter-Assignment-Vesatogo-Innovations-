import 'package:flutter/material.dart';

class CheckoutModal extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const CheckoutModal({super.key, required this.onSave});

  @override
  _CheckoutModalState createState() => _CheckoutModalState();
}

class _CheckoutModalState extends State<CheckoutModal> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedCity;

  @override
  void dispose() {
    _mobileController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _pincodeController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveCustomer() {
    if (_formKey.currentState!.validate()) {
      final customerData = {
        'mobile': _mobileController.text,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'pincode': _pincodeController.text,
        'city': _selectedCity ?? _cityController.text,
        'address': _addressController.text,
      };
      widget.onSave(customerData);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4.0), // Slight cut edges
      ),
      child: SizedBox(
        width: 400, // Reduced width to 400 pixels
        child: AlertDialog(
          title: const Text('Add Customer'),
          contentPadding: const EdgeInsets.all(
              8.0), // Reduced padding for edge-to-edge text
          content: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment
                    .stretch, // Ensure text stretches edge-to-edge
                children: [
                  TextFormField(
                    controller: _mobileController,
                    decoration: const InputDecoration(
                        labelText: 'Mobile No. *', prefixText: '+91 '),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Please enter mobile number';
                      if (value.length != 10)
                        return 'Mobile number must be 10 digits';
                      return null;
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _firstNameController,
                          decoration:
                              const InputDecoration(labelText: 'First Name'),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter first name';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _lastNameController,
                          decoration:
                              const InputDecoration(labelText: 'Last Name'),
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email ID'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeController,
                          decoration:
                              const InputDecoration(labelText: 'Pincode'),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter pincode';
                            if (value.length != 6)
                              return 'Pincode must be 6 digits';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: 'City'),
                          value: _selectedCity,
                          hint: const Text('Select'),
                          items: [
                            'Mumbai',
                            'Delhi',
                            'Bangalore',
                            'Chennai',
                            'Hyderabad'
                          ]
                              .map((city) => DropdownMenuItem(
                                  value: city, child: Text(city)))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Please select a city' : null,
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _addressController,
                    decoration:
                        const InputDecoration(labelText: 'Address Details'),
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Please enter address';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _saveCustomer,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

// Example usage in a parent widget
void showCheckoutModal(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => CheckoutModal(
      onSave: (customerData) {
        // Handle saved customer data (e.g., save to database or state management)
        print('Customer Data: $customerData');
      },
    ),
  );
}
