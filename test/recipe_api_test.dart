import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:olahrasa_mobile/services/recipe_api.dart';

void main() {
  group('RecipeApi', () {
    test('fetches the DRF catalog and parses backend recipe fields', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/recipe/api/recipes/');
        return http.Response(
          jsonEncode([
            {
              'id': 12,
              'title': 'Tumis Tempe',
              'preparation_time': 5,
              'cooking_time': 15,
              'servings': 2,
              'calories': '230.50',
              'protein': '18.00',
              'ingredients': [
                {'name': 'Tempe', 'amount': 200, 'unit': 'g'},
              ],
              'instructions': 'Iris tempe.\nTumis sampai matang.',
            },
          ]),
          200,
        );
      });
      final api = RecipeApi(
        client: client,
        baseUrl: 'https://api.olahrasa.test',
      );

      final recipes = await api.fetchRecipes();

      expect(recipes, hasLength(1));
      expect(recipes.single.title, 'Tumis Tempe');
      expect(recipes.single.totalTimeMinutes, 20);
      expect(recipes.single.calories, 230.5);
      expect(recipes.single.ingredients.single.quantityLabel, '200 g');
      api.close();
    });

    test(
      'fetches current detail data and resolves a backend image path',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/recipe/api/recipes/12/detail/');
          return http.Response(
            jsonEncode({
              'id': 12,
              'title': 'Tumis Tempe',
              'image': '/media/recipes/tempe.png',
              'nutrition_basis': 'per_serving',
              'ingredients': ['Tempe'],
              'instructions': 'Iris tempe.\n\nTumis sampai matang.',
            }),
            200,
          );
        });
        final api = RecipeApi(
          client: client,
          baseUrl: 'https://api.olahrasa.test',
        );

        final recipe = await api.fetchRecipe(12);

        expect(recipe.instructions, ['Iris tempe.', 'Tumis sampai matang.']);
        expect(recipe.ingredients.single.name, 'Tempe');
        expect(
          api.imageUrlFor(recipe),
          'https://api.olahrasa.test/media/recipes/tempe.png',
        );
        api.close();
      },
    );

    test('surfaces useful errors returned by Django', () async {
      final api = RecipeApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {'message': 'Resep tidak ditemukan.'},
            }),
            404,
          ),
        ),
        baseUrl: 'https://api.olahrasa.test',
      );

      await expectLater(
        api.fetchRecipe(404),
        throwsA(
          isA<RecipeApiException>().having(
            (error) => error.message,
            'message',
            'Resep tidak ditemukan.',
          ),
        ),
      );
      api.close();
    });

    test(
      'uses the backend Spoonacular endpoints for search and detail',
      () async {
        final client = MockClient((request) async {
          if (request.url.path.endsWith('/search/')) {
            expect(request.url.queryParameters['q'], 'tempe');
            return http.Response(
              jsonEncode({
                'results': [
                  {
                    'id': 987,
                    'title': 'Tempe Panggang',
                    'image': 'https://images.example.test/tempe.jpg',
                    'cooking_time': 20,
                    'protein': 30,
                  },
                ],
              }),
              200,
            );
          }
          expect(request.url.path, '/recipe/api/spoonacular/recipes/987/');
          return http.Response(
            jsonEncode({
              'id': 987,
              'title': 'Tempe Panggang',
              'instructions': 'Panggang sampai matang.',
            }),
            200,
          );
        });
        final api = RecipeApi(
          client: client,
          baseUrl: 'https://api.olahrasa.test',
        );

        final results = await api.searchSpoonacular('tempe');
        final detail = await api.fetchRecipe(987, spoonacular: true);

        expect(results.single.isSpoonacular, isTrue);
        expect(results.single.sourceName, 'Spoonacular');
        expect(
          results.single.imageUrl,
          'https://images.example.test/tempe.jpg',
        );
        expect(detail.sourceType, 'spoonacular');
        expect(detail.instructions, ['Panggang sampai matang.']);
        api.close();
      },
    );
  });
}
