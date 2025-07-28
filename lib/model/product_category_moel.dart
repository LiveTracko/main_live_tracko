class ProductCategoryModel {
  String? status;
  List<Data>? data;

  ProductCategoryModel({this.status, this.data});

  ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data?.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? id;
  String? name;
  String? childId;
  String? parentId;
  String? slug;
  String? image;
  String? rowOrder;
  String? metaDescription;
  String? status;
  String? created;
  String? modified;
  List<Subcategory>? subcategory;

  Data(
      {this.id,
      this.name,
      this.childId,
      this.parentId,
      this.slug,
      this.image,
      this.rowOrder,
      this.metaDescription,
      this.status,
      this.created,
      this.modified,
      this.subcategory});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    childId = json['child_id'];
    parentId = json['parent_id'];
    slug = json['slug'];
    image = json['image'];
    rowOrder = json['row_order'];
    metaDescription = json['meta_description'];
    status = json['status'];
    created = json['created'];
    modified = json['modified'];
    if (json['subcategory'] != null) {
      subcategory = <Subcategory>[];
      json['subcategory'].forEach((v) {
        subcategory!.add(Subcategory.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['child_id'] = childId;
    data['parent_id'] = parentId;
    data['slug'] = slug;
    data['image'] = image;
    data['row_order'] = rowOrder;
    data['meta_description'] = metaDescription;
    data['status'] = status;
    data['created'] = created;
    data['modified'] = modified;
    if (subcategory != null) {
      data['subcategory'] = subcategory!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Subcategory {
  String? id;
  String? name;
  String? childId;
  String? parentId;
  String? slug;
  String? image;
  String? rowOrder;
  String? metaDescription;
  String? status;
  String? created;
  String? modified;

  Subcategory(
      {this.id,
      this.name,
      this.childId,
      this.parentId,
      this.slug,
      this.image,
      this.rowOrder,
      this.metaDescription,
      this.status,
      this.created,
      this.modified});

  Subcategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    childId = json['child_id'];
    parentId = json['parent_id'];
    slug = json['slug'];
    image = json['image'];
    rowOrder = json['row_order'];
    metaDescription = json['meta_description'];
    status = json['status'];
    created = json['created'];
    modified = json['modified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['child_id'] = childId;
    data['parent_id'] = parentId;
    data['slug'] = slug;
    data['image'] = image;
    data['row_order'] = rowOrder;
    data['meta_description'] = metaDescription;
    data['status'] = status;
    data['created'] = created;
    data['modified'] = modified;
    return data;
  }
}
