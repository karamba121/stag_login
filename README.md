# stag_login

Tela Flutter responsiva de login, cadastro e recuperação de senha, com animações e temas claro e escuro que combinam com [stag_sidebar](https://github.com/karamba121/stag_sidebar) e [stag_appbar](https://github.com/karamba121/stag_appbar). Os pacotes podem ser usados separadamente.

## Demonstração

A imagem mostra o exemplo no tema claro. Execute o [exemplo](#exemplo) para experimentar os formulários.

![Tela de login STAG no tema claro, com formulário e painel lateral em gradiente](assets/login-demo.png)

## Instalação

O pacote requer Flutter 3.47 ou superior e Dart 3.13 ou superior. Enquanto o pacote não estiver publicado, adicione-o a partir de um checkout local, ajustando o caminho:

```yaml
dependencies:
  stag_login:
    path: ../stag_login
  material_ui: ^1.12.0
```

Adicione `material_ui` ao aplicativo quando ele importar esse pacote diretamente, como no exemplo abaixo.

## Uso

```dart
import 'package:material_ui/material_ui.dart';
import 'package:stag_login/stag_login.dart';

StagLogin(
  title: 'Minha aplicação',
  onLogin: (data) async {
    // Chame seu serviço usando data.name e data.password.
    return null; // Ou uma mensagem de erro para exibir ao usuário.
  },
  onSignup: (data) async => null,
  onRecoverPassword: (email) async => null,
  onSubmitAnimationCompleted: () {
    // Faça a navegação após autenticação bem-sucedida.
  },
  providers: [
    StagLoginProvider(
      label: 'Continuar com Google',
      icon: const Icon(Icons.login),
      callback: () async => null,
    ),
  ],
)
```

Os callbacks seguem o padrão de integração do flutter_login: retornam `null` em caso de sucesso ou uma mensagem de erro. Eles não realizam autenticação automaticamente. Cadastro, recuperação e provedores são opcionais. O callback de conclusão é chamado após login, cadastro ou provedor bem-sucedido; recuperação mostra uma confirmação na tela.

Use `dark: true` para o tema escuro, `panel` para fornecer uma imagem ou widget no painel de telas largas, e `userValidator` e `passwordValidator` para regras próprias. Por padrão, o identificador deve ser um e-mail e a senha não pode estar vazia; a confirmação deve corresponder à senha. Valide os dados também no servidor. As mensagens padrão estão em português.

## Exemplo

Para executar o [aplicativo de exemplo](example) no Chrome:

```sh
cd example
flutter pub get
flutter run -d chrome
```

O exemplo usa callbacks fictícios e não autentica usuários.

## Repositórios

- [stag_login](https://github.com/karamba121/stag_login)
- [stag_sidebar](https://github.com/karamba121/stag_sidebar)
- [stag_appbar](https://github.com/karamba121/stag_appbar)

## Licença

[BSD 3-Clause](LICENSE).

## Publicação

Revise os metadados de repositório e o nome disponível no pub.dev antes da publicação. Execute `flutter pub publish --dry-run` e, depois de revisar o pacote, `flutter pub publish`.
