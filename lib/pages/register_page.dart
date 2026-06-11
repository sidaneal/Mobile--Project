import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../widgets/shell.dart';

class RegisterPage
    extends ConsumerStatefulWidget {
  const RegisterPage({
    super.key,
  });

  @override
  ConsumerState<RegisterPage>
  createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends ConsumerState<
        RegisterPage> {
  final name =
  TextEditingController();

  final email =
  TextEditingController();

  final password =
  TextEditingController();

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
                    'Create customer account',
                    style: Theme.of(
                        context)
                        .textTheme
                        .headlineSmall,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextField(
                    controller:
                    name,
                    decoration:
                    const InputDecoration(
                      labelText:
                      'Full name',
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  TextField(
                    controller:
                    email,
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
                        if (name.text
                            .trim()
                            .isEmpty ||
                            email.text
                                .trim()
                                .isEmpty ||
                            password.text
                                .trim()
                                .length <
                                4) {
                          setState(
                                () {
                              error =
                              'Please enter a name, email, and password of at least 4 characters.';
                            },
                          );
                          return;
                        }

                        final message =
                        await ref
                            .read(
                          sessionProvider
                              .notifier,
                        )
                            .register(
                          name.text,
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
                        'Register and continue',
                      ),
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
