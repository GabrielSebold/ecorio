import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecorio/ecorio_app.dart';
import 'package:ecorio/ecorio_repository.dart';
import 'package:ecorio/interest_store.dart';

class MemoryInterestStore implements InterestStore {
  Set<int> values = {};
  bool failSave = false;
  @override
  Future<Set<int>> load() async => {...values};
  @override
  Future<void> save(Set<int> interests) async {
    if (failSave) throw Exception('Storage unavailable');
    values = {...interests};
  }
}

void main() {
  testWidgets('Busca por material e filtro sem ponto cadastrado', (
    tester,
  ) async {
    await tester.pumpWidget(
      EcoRioApp(
        repository: MemoryEcoRioRepository(),
        interestStore: MemoryInterestStore(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pilhas');
    await tester.pumpAndSettle();
    expect(find.text('1 categorias encontradas'), findsOneWidget);
    await tester.tap(find.text('Pilhas e baterias'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Consultar pontos de demonstração'));
    await tester.tap(find.text('Consultar pontos de demonstração'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhum ponto cadastrado'), findsOneWidget);
  });
  testWidgets('Interesse em campanha pode ser marcado e desmarcado', (
    tester,
  ) async {
    final store = MemoryInterestStore();
    await tester.pumpWidget(
      EcoRioApp(
        repository: MemoryEcoRioRepository(),
        interestStore: store,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campanhas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tenho interesse').first);
    await tester.tap(find.text('Tenho interesse').first);
    await tester.pumpAndSettle();
    expect(store.values, {0});
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      EcoRioApp(
        repository: MemoryEcoRioRepository(),
        interestStore: store,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campanhas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Interesse salvo neste dispositivo'));
    expect(find.text('Interesse salvo neste dispositivo'), findsOneWidget);
    await tester.tap(find.text('Interesse salvo neste dispositivo'));
    await tester.pumpAndSettle();
    expect(find.text('Interesse salvo neste dispositivo'), findsNothing);
    expect(store.values, isEmpty);
  });
  testWidgets('Falha ao salvar mantém a seleção anterior', (tester) async {
    final store = MemoryInterestStore()..failSave = true;
    await tester.pumpWidget(
      EcoRioApp(
        repository: MemoryEcoRioRepository(),
        interestStore: store,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campanhas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tenho interesse').first);
    await tester.tap(find.text('Tenho interesse').first);
    await tester.pumpAndSettle();
    expect(store.values, isEmpty);
    expect(find.textContaining('Não foi possível salvar.'), findsOneWidget);
    expect(find.text('Interesse salvo neste dispositivo'), findsNothing);
  });
}
