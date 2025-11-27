class Restaurant {
  String? id;
  String? name;
  String? description;
  String? pictureId;
  String? city;
  double? rating;
  
  // Detail
  String? address;
  List<Category>? categories;
  Menus? menus;
  List<CustomerReview>? customerReviews;

  Restaurant({
    this.id,
    this.name,
    this.description,
    this.pictureId,
    this.city,
    this.rating,
    this.address,
    this.categories,
    this.menus,
    this.customerReviews,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      pictureId: json['pictureId'] as String?,
      city: json['city'] as String?,
      rating: (json['rating'] as num?)?.toDouble(), 
    );
  }

  factory Restaurant.fromDetailJson(Map<String, dynamic> json) {
    var restaurant = Restaurant.fromJson(json); 

    restaurant.address = json['address'] as String?;
    
    if (json['categories'] is List) {
      restaurant.categories = (json['categories'] as List)
          .map((i) => Category.fromJson(i as Map<String, dynamic>))
          .toList();
    }
    
    if (json['menus'] is Map<String, dynamic>) {
      restaurant.menus = Menus.fromJson(json['menus'] as Map<String, dynamic>);
    }
    
    if (json['customerReviews'] is List) {
      restaurant.customerReviews = (json['customerReviews'] as List)
          .map((i) => CustomerReview.fromJson(i as Map<String, dynamic>))
          .toList();
    }

    return restaurant;
  }
}

class Category {
  String? name;

  Category({this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      name: json['name'] as String?,
    );
  }
}

class Menus {
  List<MenuItem>? foods;
  List<MenuItem>? drinks;

  Menus({this.foods, this.drinks});

  factory Menus.fromJson(Map<String, dynamic> json) {
    return Menus(
      foods: (json['foods'] as List)
          .map((i) => MenuItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      drinks: (json['drinks'] as List)
          .map((i) => MenuItem.fromJson(i as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MenuItem {
  String? name;

  MenuItem({this.name});

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      name: json['name'] as String?,
    );
  }
}

class CustomerReview {
  String? name;
  String? review;
  String? date;

  CustomerReview({this.name, this.review, this.date});

  factory CustomerReview.fromJson(Map<String, dynamic> json) {
    return CustomerReview(
      name: json['name'] as String?,
      review: json['review'] as String?,
      date: json['date'] as String?,
    );
  }
}