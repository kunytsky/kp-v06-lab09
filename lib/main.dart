import 'package:material_ui/material_ui.dart';

void main() => runApp(const AccessApp());

enum Screen { login, signup, reset }

class AccessApp extends StatelessWidget {
  const AccessApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff174955),
        primary: const Color(0xff164450),
        error: const Color(0xffa22b21),
      ),
      scaffoldBackgroundColor: const Color(0xfff6f5f0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffc7cfce)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: const Color(0xff164450),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Color(0xff162936),
        ),
      ),
    ),
    home: const AccessPage(Screen.login),
  );
}

class AccessPage extends StatefulWidget {
  const AccessPage(this.screen, {super.key});
  final Screen screen;
  @override
  State<AccessPage> createState() => _AccessPageState();
}

class _AccessPageState extends State<AccessPage> {
  final formKey = GlobalKey<FormState>();
  bool hidden = true;
  bool get login => widget.screen == Screen.login;
  bool get signup => widget.screen == Screen.signup;
  bool get reset => widget.screen == Screen.reset;

  void open(Screen page) {
    FocusScope.of(context).unfocus();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => AccessPage(page)),
    );
  }

  String? check(String? value, String field) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Заповніть поле';
    if (field == 'email' &&
        !RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$').hasMatch(text)) {
      return 'Перевірте формат електронної адреси';
    }
    if (field == 'password' && text.characters.length < 7) {
      return 'Мінімум 7 символів';
    }
    return null;
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          login
              ? 'Вхід'
              : signup
              ? 'Реєстрація'
              : 'Відновлення пароля',
        ),
        content: const Text(
          'Перевірку пройдено. Це навчальна форма. Дані залишилися на пристрої.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Гаразд'),
          ),
        ],
      ),
    );
  }

  Widget field(String id, String label, IconData icon) {
    final secret = id == 'password';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey(id),
        obscureText: secret && hidden,
        autocorrect: false,
        keyboardType: id == 'email'
            ? TextInputType.emailAddress
            : TextInputType.text,
        textInputAction: secret || reset
            ? TextInputAction.done
            : TextInputAction.next,
        validator: (v) => check(v, id),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),

          suffixIcon: secret
              ? IconButton(
                  tooltip: hidden ? 'Показати пароль' : 'Сховати пароль',
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => hidden = !hidden),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/mark.png',
              width: 72,
              height: 72,
              semanticLabel: 'Кадр',
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          login
              ? 'Вхід'
              : signup
              ? 'Реєстрація'
              : 'Відновлення пароля',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          login
              ? 'Увійдіть до своєї колекції фільмів.'
              : signup
              ? 'Створіть обліковий запис.'
              : 'Вкажіть адресу свого облікового запису.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        if (signup) field('name', 'Ім’я', Icons.person_outline),
        field(
          'email',
          reset ? 'Електронна пошта' : 'Логін (email)',
          Icons.alternate_email,
        ),
        if (!reset) field('password', 'Пароль', Icons.lock_outline),
        ElevatedButton(
          onPressed: submit,
          child: Text(
            login
                ? 'Увійти'
                : signup
                ? 'Зареєструватися'
                : 'Скинути пароль',
          ),
        ),
        const SizedBox(height: 10),
        if (login) ...[
          OutlinedButton(
            onPressed: () => open(Screen.signup),
            child: const Text('Створити акаунт'),
          ),
          TextButton(
            onPressed: () => open(Screen.reset),
            child: const Text('Забули пароль?'),
          ),
        ] else
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Повернутися до входу'),
          ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(key: formKey, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
