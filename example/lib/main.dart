import 'package:material_ui/material_ui.dart';
import 'package:stag_login/stag_login.dart';

void main() => runApp(const MaterialApp(home: Scaffold(body: Demo())));

class Demo extends StatelessWidget {
  const Demo({super.key});

  @override
  Widget build(BuildContext context) => StagLogin(
    onLogin: (data) async => null,
    onSignup: (data) async => null,
    onRecoverPassword: (email) async => null,
    onSubmitAnimationCompleted: () => ScaffoldMessenger.of(context)
        .showSnackBar(
          const SnackBar(
            content: Text('Autenticação de demonstração concluída.'),
          ),
        ),
  );
}
