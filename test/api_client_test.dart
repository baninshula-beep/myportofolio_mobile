// Automated tests for ApiClient (Education endpoints)
// These tests use a MockClient to simulate the Django REST API.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://example.com';

  group('ApiClient Education API', () {
    test('getEducations returns list of Education objects', () async {
      // Mock JSON response from the server
      final mockResponse = jsonEncode([
        {
          'id': 1,
          'institution': 'Universitas A',
          'degree': 'S1 Teknik',
          'year': '2020-2024',
          'graduation_year': 2024,
          'star_count': 5,
          'is_starred': true,
        },
        {
          'id': 2,
          'institution': 'Universitas B',
          'degree': 'S2 Ilmu Komputer',
          'year': '2025-2027',
          'graduation_year': 2027,
          'star_count': 0,
          'is_starred': false,
        },
      ]);

      final client = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/v1/education/'));
        return http.Response(
          mockResponse,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);
      final list = await api.getEducations();

      expect(list, isA<List<Education>>());
      expect(list, hasLength(2));
      expect(list[0].institution, 'Universitas A');
      expect(list[1].graduationYear, 2027);
    });

    test('createEducation sends token and returns created Education', () async {
      final newEducation = Education(
        institution: 'Universitas C',
        degree: 'S1 Matematika',
        year: '2021-2025',
        graduationYear: 2025,
      );

      final mockResponse = jsonEncode({
        'id': 3,
        'institution': newEducation.institution,
        'degree': newEducation.degree,
        'year': newEducation.year,
        'graduation_year': newEducation.graduationYear,
        'star_count': 0,
        'is_starred': false,
      });

      final client = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/v1/education/'));
        expect(request.headers['Authorization'], equals('Token TESTTOKEN'));
        // Body should contain the JSON representation without the id, star fields
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['institution'], newEducation.institution);
        expect(body['degree'], newEducation.degree);
        expect(body['year'], newEducation.year);
        expect(body.containsKey('id'), isFalse);
        expect(body.containsKey('star_count'), isFalse);
        expect(body.containsKey('is_starred'), isFalse);
        return http.Response(
          mockResponse,
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: baseUrl);
      final created = await api.createEducation(
        newEducation,
        token: 'TESTTOKEN',
      );

      expect(created.id, 3);
      expect(created.institution, newEducation.institution);
    });

    test(
      'GET returning non‑2xx throws ApiException with status code',
      () async {
        final client = MockClient((request) async {
          return http.Response('Unauthorized', 401);
        });
        final api = ApiClient(client: client, baseUrl: baseUrl);

        expect(
          api.getEducations(),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );
  });
}
