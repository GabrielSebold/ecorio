# EcoRio

Guia de Descarte Consciente em Rio do Sul. Projeto acadêmico em Flutter.

**Equipe:** Gabriel Sebold dos Santos e Leonardo Casa Nova.
**Disciplina:** Desenvolvimento para Plataformas Móveis — UNIDAVI.
**Professor:** Sandro Alencar Fernandes.

## Executar

```sh
flutter pub get
flutter run -d chrome
```

Android: conectar dispositivo ou emulador e executar `flutter run` selecionando o dispositivo.

## Validar

```sh
flutter analyze
flutter test
flutter build web --no-wasm-dry-run
```

O SDK instalado apresentou falha de análise com caminhos que contêm acentos. As verificações passaram em cópia com caminho sem acentos. Use uma pasta como `C:/dev/ecorio` se necessário.

## Entrega final - 01/12/2026

Navegação, busca e detalhe de materiais; filtro de pontos e mapa real de Rio do Sul com OpenStreetMap, zoom, movimentação e recentralização; campanhas demonstrativas e interesse salvo localmente com `SharedPreferencesAsync`.

O mapa é real; os dois marcadores e as campanhas são fictícios. Não há serviço de coleta confirmado nas posições demonstrativas. O interesse persiste ao reabrir no mesmo dispositivo ou navegador, sem enviar notificações. Limpar os dados apaga as seleções. Não há servidor próprio ou validação externa. Execução em Android ainda não verificada: o ambiente utilizado não possui Android SDK configurado.

A aplicação bloqueia alterações durante leitura e gravação. Em falha de leitura, oferece nova tentativa. Em falha ao salvar, mantém o estado anterior e informa o problema.

### Verificações em 30/11/2026

- `flutter analyze`: sem problemas.
- `flutter test`: quatro testes aprovados, incluindo restauração, cancelamento e falha ao salvar.
- `flutter build web --no-wasm-dry-run`: concluído.
- Navegador: interesse mantido após recarregar, sem erros JavaScript e mapa carregado.

Os testes automatizados usam um armazenamento em memória injetável. A gravação real no navegador também foi conferida. Referência da biblioteca: https://pub.dev/packages/shared_preferences .

### Materiais para apresentação

Em `docs/entrega_final/`: documentação final, apresentação editável e PDF, roteiro, vídeo com narração sintética em português (aproximadamente 2min33s), capturas atuais e planejamento original. A dupla pode substituir a narração pelas próprias vozes usando o roteiro.

O mapa depende de internet e carrega imagens de `tile.openstreetmap.org`, com créditos visíveis aos colaboradores do OpenStreetMap. O provedor recebe as requisições de rede necessárias à exibição; o aplicativo não solicita localização do dispositivo. No Android, há permissão de internet no manifesto principal. Os tiles usam o cache padrão do flutter_map 8.3.2. Política: https://operations.osmfoundation.org/policies/tiles/ .

Centro geográfico de referência: perfil municipal do CISAMAVI — https://cisamavi.sc.gov.br/municipios-consorciados/municipios/rio-do-sul .

Repositório: https://github.com/GabrielSebold/ecorio . Os PDFs de origem e a pasta de referências auxiliares não são publicados.

## Próxima etapa

Escuta comunitária, pontos de coleta confirmados, notificações agendadas, testes em Android e avaliação com usuários. Não houve parceria ou impacto social medido.

A documentação, o relatório e os prints estão em `docs/`. A divisão de tarefas e o cronograma são propostas a revisar pela dupla.

Fonte pública consultada: https://pld.ima.sc.gov.br/ (IMA/SC), sem integração ou parceria.
