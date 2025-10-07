import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'cart_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  String paymentMethod = 'Cash';
  bool _isLoadingLocation = false;

  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController securityCodeController = TextEditingController();
  final TextEditingController nameOnCardController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  double get totalAmount {
    return CartScreen.cartItems.values.fold(0.0, (sum, item) {
      final product = item['product'] as Product;
      final quantity = item['quantity'] as int;
      return sum + (product.price * quantity);
    });
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) return 'This field is required';
    return null;
  }

  Future<bool> _requestLocationPermission() async {
    final status = await Permission.location.status;
    
    if (status.isGranted) {
      return true;
    }
    
    if (status.isDenied) {
      final result = await Permission.location.request();
      return result.isGranted;
    }
    
    return false;
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location services are disabled. Please enable them.'),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      // Check location permission
      bool hasPermission = await _requestLocationPermission();
      if (!hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission is required to detect your location.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // For demonstration, we'll create a mock city name based on coordinates
      // In a real app, you'd use reverse geocoding or a geocoding service
      String detectedCity = _getCityFromCoordinates(position.latitude, position.longitude);
      
      setState(() {
        cityController.text = detectedCity;
        _isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location detected: $detectedCity'),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get location: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getCityFromCoordinates(double latitude, double longitude) {
    // This is a simplified mock function. In a real app, you'd use:
    // - Google Geocoding API
    // - OpenStreetMap Nominatim
    // - Other reverse geocoding services
    
    // For demo purposes, let's create some mock city detection
    if (latitude > 40.0 && latitude < 41.0 && longitude > -74.5 && longitude < -73.5) {
      return "New York";
    } else if (latitude > 34.0 && latitude < 35.0 && longitude > -118.5 && longitude < -118.0) {
      return "Los Angeles";
    } else if (latitude > 51.4 && latitude < 51.6 && longitude > -0.2 && longitude < 0.1) {
      return "London";
    } else {
      // Generic location based on coordinates
      return "Current Location (${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)})";
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = CartScreen.cartItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Shipping Information",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              TextFormField(
                decoration: const InputDecoration(labelText: 'First Name'),
                validator: _requiredValidator,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Last Name'),
                validator: _requiredValidator,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                validator: _requiredValidator,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Address'),
                validator: _requiredValidator,
              ),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: cityController,
                      decoration: const InputDecoration(labelText: 'City'),
                      validator: _requiredValidator,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                      icon: _isLoadingLocation 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.location_on, size: 18),
                      label: Text(
                        _isLoadingLocation ? 'Detecting...' : 'Select Location',
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade100,
                        foregroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Postal Code'),
                validator: _requiredValidator,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Phone Number'),
                validator: _requiredValidator,
              ),

              const SizedBox(height: 20),
              const Text(
                "Payment Method",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              DropdownButton<String>(
                value: paymentMethod,
                items:
                    ['Cash', 'Credit Card', 'Debit Card'].map((method) {
                      return DropdownMenuItem<String>(
                        value: method,
                        child: Text(method),
                      );
                    }).toList(),
                onChanged: (value) => setState(() => paymentMethod = value!),
              ),

              if (paymentMethod != 'Cash') ...[
                TextFormField(
                  controller: cardNumberController,
                  decoration: const InputDecoration(labelText: 'Card Number'),
                  validator: _requiredValidator,
                ),
                TextFormField(
                  controller: expiryDateController,
                  decoration: const InputDecoration(labelText: 'Expiry Date'),
                  validator: _requiredValidator,
                ),
                TextFormField(
                  controller: securityCodeController,
                  decoration: const InputDecoration(labelText: 'Security Code'),
                  validator: _requiredValidator,
                ),
                TextFormField(
                  controller: nameOnCardController,
                  decoration: const InputDecoration(labelText: 'Name on Card'),
                  validator: _requiredValidator,
                ),
              ],

              const SizedBox(height: 20),
              const Text(
                "Order Summary",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ...cartItems.entries.map((entry) {
                final product = entry.value['product'] as Product;
                final quantity = entry.value['quantity'] as int;
                final total = product.price * quantity;

                return ListTile(
                  title: Text('${product.name} x$quantity'),
                  trailing: Text('\$${total.toStringAsFixed(2)}'),
                );
              }).toList(),

              const Divider(),
              ListTile(
                title: const Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: Text('\$${totalAmount.toStringAsFixed(2)}'),
              ),
              const SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order Placed Successfully!'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  child: const Text('Pay Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
