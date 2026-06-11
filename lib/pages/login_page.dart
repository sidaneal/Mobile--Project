import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../widgets/shell.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends ConsumerState<LoginPage> {
  final email =
  TextEditingController(
    text: '',
  );

  final password =
  TextEditingController(
    text: '',
  );

  String? error;

  @override
  Widget build(BuildContext context) {
    return Shell(
      child: Center(
        child: ConstrainedBox(
          constraints:
          const BoxConstraints(
            maxWidth: 420,
          ),
          child: Card(
            child: Padding(
              padding:
              const EdgeInsets.all(
                20,
              ),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  Text(
                    'Welcome back',
                    style: Theme.of(
                        context)
                        .textTheme
                        .headlineSmall,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextField(
                    controller: email,
                    decoration:
                    const InputDecoration(
                      labelText:
                      'Email',
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  TextField(
                    controller:
                    password,
                    obscureText:
                    true,
                    decoration:
                    const InputDecoration(
                      labelText:
                      'Password',
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding:
                      const EdgeInsets
                          .only(
                        top: 10,
                      ),
                      child: Text(
                        error!,
                        style:
                        const TextStyle(
                          color:
                          Colors.red,
                        ),
                      ),
                    ),
                  const SizedBox(
                    height: 16,
                  ),
                  SizedBox(
                    width:
                    double.infinity,
                    child:
                    FilledButton(
                      onPressed:
                          () async {
                        final message =
                        await ref
                            .read(
                          sessionProvider
                              .notifier,
                        )
                            .login(
                          email.text,
                          password
                              .text,
                        );

                        if (!mounted) {
                          return;
                        }

                        if (message !=
                            null) {
                          setState(() {
                            error =
                                message;
                          });
                        }
                      },
                      child:
                      const Text(
                        'Login',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.go(
                        '/register',
                      );
                    },
                    child:
                    const Text(
                      'Create customer account',
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}