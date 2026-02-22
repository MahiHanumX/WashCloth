import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../core/service/graphql_provider.dart';
import '../core/service/query/queries_home.dart';
import '../model/category_model.dart';
import '../model/service_model.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final client = ref.read(graphQLClientProvider);
  final result = await client.query(
    QueryOptions(
      document: gql(getAllCategoriesQuery),
      fetchPolicy: FetchPolicy.networkOnly,
    ),
  );

  if (result.hasException) {
    // You might want to handle specific exceptions here
    throw result.exception!;
  }

  final List<dynamic> categoriesData = result.data?['getAllCategories'] ?? [];
  return categoriesData.map((json) => Category.fromJson(json)).toList();
});

final servicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
  final client = ref.read(graphQLClientProvider);
  final result = await client.query(
    QueryOptions(
      document: gql(getAllServicesQuery),
      fetchPolicy: FetchPolicy.networkOnly,
    ),
  );

  if (result.hasException) {
    throw result.exception!;
  }

  final List<dynamic> servicesData = result.data?['getAllServices'] ?? [];
  return servicesData.map((json) => ServiceModel.fromJson(json)).toList();
});
