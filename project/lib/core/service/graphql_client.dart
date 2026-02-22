import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppGraphQLClient {
  static const String baseUrl = 'http://192.168.1.41:3000';
  static HttpLink httpLink = HttpLink('$baseUrl/graphql');

  static GraphQLClient create() {
    final Link Auth_Link = AuthLink(
      getToken: () async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        return token != null ? 'Bearer $token' : null;
      },
    );

    final Link link = Auth_Link.concat(httpLink);

    return GraphQLClient(
      link: link,
      cache: GraphQLCache(store: HiveStore()),
    );
  }
}
