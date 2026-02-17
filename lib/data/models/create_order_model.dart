class CreateOrderModel {
  final int restaurantId;
  final String paymentMode;
  final DeliveryAddress deliveryAddress;
  final List<OrderItem> items;
  final double pickupLatitude;
  final double pickupLongitude;
  final double deliveryLatitude;
  final double deliveryLongitude;

  CreateOrderModel({
    required this.restaurantId,
    required this.paymentMode,
    required this.deliveryAddress,
    required this.items,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
  });

  Map<String, dynamic> toJson() {
    return {
      "restaurantId": restaurantId, // ✅ int, not string
      "paymentMode": paymentMode,
      "deliveryAddress": deliveryAddress.toJson(),
      "items": items.map((e) => e.toJson()).toList(),
      "pickupLatitude": pickupLatitude,
      "pickupLongitude": pickupLongitude,
      "deliveryLatitude": deliveryLatitude,
      "deliveryLongitude": deliveryLongitude,
    };
  }

}

class DeliveryAddress {
  final String name;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pincode;

  DeliveryAddress({
    required this.name,
    required this.phone,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "phone": phone,
      "addressLine1": addressLine1,
      "addressLine2": addressLine2,
      "city": city,
      "state": state,
      "pincode": pincode,
    };
  }
}

class OrderItem {
  final int dishId;
  final String dishName;
  final double price;
  final int quantity;

  OrderItem({
    required this.dishId,
    required this.dishName,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      "dishId": dishId,
      "dishName": dishName,
      "price": price,
      "quantity": quantity,
    };
  }
}
