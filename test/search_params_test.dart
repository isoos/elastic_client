import 'package:elastic_client/elastic_client.dart';
import 'package:test/test.dart';

void main() {
  group('search params', () {
    late _RecordingTransport transport;
    late Client client;

    setUp(() {
      transport = _RecordingTransport();
      client = Client(transport);
    });

    test('sends only the default params when params is not given', () async {
      await client.search(index: 'test');

      expect(transport.requests.single.params, {
        'search_type': 'dfs_query_then_fetch',
      });
    });

    test('adds params to the URL query parameters', () async {
      await client.search(
        index: 'test',
        params: {'preference': 'user-1', 'routing': 'shard-key'},
      );

      expect(transport.requests.single.params, {
        'search_type': 'dfs_query_then_fetch',
        'preference': 'user-1',
        'routing': 'shard-key',
      });
    });

    test('params override the default params', () async {
      await client.search(
        index: 'test',
        params: {'search_type': 'query_then_fetch'},
      );

      expect(transport.requests.single.params, {
        'search_type': 'query_then_fetch',
      });
    });

    test('IndexRef.search passes params through', () async {
      await client.index(name: 'test').search(params: {'preference': 'user-1'});

      expect(transport.requests.single.pathSegments, ['test', '_search']);
      expect(transport.requests.single.params, {
        'search_type': 'dfs_query_then_fetch',
        'preference': 'user-1',
      });
    });
  });
}

/// Records the requests and returns an empty search result.
class _RecordingTransport implements Transport {
  final requests = <Request>[];

  @override
  Future<Response> send(Request request) async {
    requests.add(request);
    return Response(200, '{"hits":{"total":{"value":0},"hits":[]}}');
  }

  @override
  Future close() async {}
}
