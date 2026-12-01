# stag_login

Tela Flutter responsiva de login, cadastro e recuperação de senha, com temas claro e escuro inspirados em stag_sidebar e stag_appbar.

## Uso

Adicione `stag_login` às dependências do aplicativo depois de publicar o pacote, ou use uma dependência local durante o desenvolvimento.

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

Para executar a demonstração no Chrome:

```sh
cd example
flutter pub get
flutter run -d chrome
```

O exemplo usa callbacks fictícios e não autentica usuários. O pacote requer Flutter 3.47 ou superior e Dart 3.13 ou superior. Para importar `material_ui` diretamente no aplicativo, adicione-o também às dependências do aplicativo.

## Publicação

Revise os metadados de repositório e o nome disponível no pub.dev antes da publicação. Execute `flutter pub publish --dry-run` e, depois de revisar o pacote, `flutter pub publish`.
