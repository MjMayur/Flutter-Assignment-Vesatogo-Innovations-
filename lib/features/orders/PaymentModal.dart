import 'package:flutter/material.dart';

class PaymentModal extends StatefulWidget {
  final double totalAmount;
  final Function(Map<String, dynamic>) onPay;

  const PaymentModal(
      {super.key, required this.totalAmount, required this.onPay});

  @override
  _PaymentModalState createState() => _PaymentModalState();
}

class _PaymentModalState extends State<PaymentModal> {
  final _formKey = GlobalKey<FormState>();
  String? _paymentType = 'Cash';
  bool _isDineIn = true;
  bool _isCredit = false;
  double _discount = 0.0;
  double _tip = 0.0;

  // Tax calculations (2.5% IGST + 2.5% SGST)
  double get _igst => widget.totalAmount * 0.025;
  double get _sgst => widget.totalAmount * 0.025;
  double get _taxTotal => _igst + _sgst;
  double get _grandTotal => widget.totalAmount + _taxTotal - _discount + _tip;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
            4.0), // Slight cut edges (adjust to 0.0 for no curve)
      ),
      child: SizedBox(
        width: 500, // Increased width to 500 pixels
        child: AlertDialog(
          title: const Text('Payment Details'),
          contentPadding: const EdgeInsets.all(16.0),
          content: SingleChildScrollView(
            scrollDirection: Axis.vertical, // Ensure vertical scrolling
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => setState(() => _isDineIn = true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isDineIn ? Colors.orange : null,
                          foregroundColor: _isDineIn ? Colors.white : null,
                        ),
                        child: const Text('Dine In'),
                      ),
                      const SizedBox(width: 70),
                      ElevatedButton(
                        onPressed: () => setState(() => _isDineIn = false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: !_isDineIn ? Colors.orange : null,
                          foregroundColor: !_isDineIn ? Colors.white : null,
                        ),
                        child: const Text('Take Away'),
                      ),
                      const Spacer(),
                      Checkbox(
                        value: _isCredit,
                        onChanged: (value) =>
                            setState(() => _isCredit = value ?? false),
                        activeColor: Colors.orange,
                      ),
                      const Text('Credit'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Amount Payable',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.red),
                  ),
                  Text(
                    '₹${widget.totalAmount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPaymentOption('Cash', Icons.money),
                      _buildPaymentOption('Card', Icons.credit_card),
                      _buildPaymentOption('Credit', Icons.credit_score),
                      _buildPaymentOption('UPI', Icons.payment),
                      _buildPaymentOption(
                          'Paytm', Icons.account_balance_wallet),
                      _buildPaymentOption('Others', Icons.more_horiz),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Item(s): ${4}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge), // Placeholder qty
                  Text('Qty: ${4}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge), // Placeholder qty
                  Text('IGST (2.5%): ₹${_igst.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                  Text('SGST (2.5%): ₹${_sgst.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                  Text('Tax: ₹${_taxTotal.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                  TextFormField(
                    decoration:
                        const InputDecoration(labelText: 'Add Discount %'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {
                      _discount = (double.tryParse(value) ?? 0) /
                          100 *
                          widget.totalAmount;
                    }),
                  ),
                  TextFormField(
                    decoration:
                        const InputDecoration(labelText: 'Add Tip/Clarity'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {
                      _tip = double.tryParse(value) ?? 0;
                    }),
                  ),
                  const SizedBox(height: 16),
                  Text('Grand Total: ₹${_grandTotal.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineSmall),
                  CheckboxListTile(
                    title: const Text('Complimentary Bill'),
                    value: false, // Placeholder, can be made dynamic
                    onChanged: (value) {},
                    activeColor: Colors.orange,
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
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  final paymentData = {
                    'paymentType': _paymentType,
                    'isDineIn': _isDineIn,
                    'isCredit': _isCredit,
                    'amountPayable': widget.totalAmount,
                    'discount': _discount,
                    'tip': _tip,
                    'grandTotal': _grandTotal,
                    'igst': _igst,
                    'sgst': _sgst,
                    'taxTotal': _taxTotal,
                  };
                  widget.onPay(paymentData);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Pay'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String type, IconData icon) {
    return GestureDetector(
      onTap: () => setState(() => _paymentType = type),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor:
                _paymentType == type ? Colors.orange : Colors.grey[300],
            child: Icon(icon,
                color: _paymentType == type ? Colors.white : Colors.black),
          ),
          const SizedBox(height: 4),
          Text(type),
        ],
      ),
    );
  }
}
