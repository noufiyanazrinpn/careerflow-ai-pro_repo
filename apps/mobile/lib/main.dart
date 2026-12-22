import 'package:careerflow_mobile/features/resume/presentation/resume_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:careerflow_mobile/features/dashboard/data/dashboard_repository.dart';
import 'package:careerflow_mobile/features/dashboard/presentation/dashboard_cubit.dart';
import 'package:careerflow_mobile/core/network/api_client.dart';
import 'package:careerflow_mobile/features/auth/data/auth_repository.dart';
import 'package:careerflow_mobile/features/auth/presentation/auth_cubit.dart';
import 'package:careerflow_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:careerflow_mobile/features/dashboard/presentation/pages/add_application_page.dart';
import 'features/dashboard/presentation/pages/application_details_page.dart';
import 'features/resume/data/resume_repository.dart';
import 'features/resume/presentation/pages/resume_analyzer_page.dart';

void main() {
  runApp(const CareerFlowApp());
}

class CareerFlowApp extends StatelessWidget {
  const CareerFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF7768E8);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiClient>(
          create: (_) => ApiClient(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepository(
            apiClient: context.read<ApiClient>(),
          ),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (context) => DashboardRepository(
            apiClient: context.read<ApiClient>(),
          ),
        ),
        RepositoryProvider<ResumeRepository>(
          create: (context) => ResumeRepository(
            context.read<ApiClient>().dio,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(
              context.read<AuthRepository>(),
            )..restoreSession(),
          ),
          BlocProvider<DashboardCubit>(
            create: (context) => DashboardCubit(
              context.read<DashboardRepository>(),
            ),
          ),
          BlocProvider<ResumeCubit>(
            create: (context) => ResumeCubit(
              context.read<ResumeRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CareerFlow AI',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF7F8FC),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFEDF0F5)),
              ),
            ),
          ),
          home: const AppGate(),
        ),
      ),
    );
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          return const DashboardPage();
        }

        if (state.status == AuthStatus.initial ||
            state.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return const LoginPage();
      },
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();

    context.read<DashboardCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('careerflow.ai',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthCubit>().logout();
            },
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state.status == DashboardStatus.loading ||
              state.status == DashboardStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.status == DashboardStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Unable to load dashboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.errorMessage ?? 'Something went wrong.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        context.read<DashboardCubit>().load();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('YOUR CAREER, IN FLOW',
                  style: TextStyle(
                      color: Color(0xFF7768E8),
                      letterSpacing: 1.3,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Good morning, Alex.',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text("Here's what's happening with your job search.",
                  style: TextStyle(color: Color(0xFF9298AA))),
              const SizedBox(height: 22),
              Row(children: [
                Expanded(
                    child: _MetricCard(
                        label: 'Applications',
                        value: '${state.applications}',
                        icon: Icons.work_outline_rounded)),
                const SizedBox(width: 12),
                Expanded(
                    child: _MetricCard(
                        label: 'Interviews',
                        value: '${state.interviews}',
                        icon: Icons.calendar_today_rounded)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _MetricCard(
                        label: 'Offers',
                        value: '${state.offers}',
                        icon: Icons.emoji_events_outlined)),
                const SizedBox(width: 12),
                Expanded(
                    child: _MetricCard(
                        label: 'Saved jobs',
                        value: '${state.saved}',
                        icon: Icons.bookmark_border_rounded)),
              ]),
              const SizedBox(height: 24),
              const Text('Recent applications',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (state.items.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No applications yet. Add your first job application!',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ...state.items.map(
                  (item) => Card(
                    child: ListTile(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ApplicationDetailsPage(
                              application: item,
                            ),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFF0EDFF),
                        child: Text(
                          item.company.isEmpty
                              ? '?'
                              : item.company[0].toUpperCase(),
                          style: const TextStyle(color: Color(0xFF7768E8)),
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Text(
                        item.location.isEmpty
                            ? item.company
                            : '${item.company} · ${item.location}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.status.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF7768E8),
                              fontSize: 11,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit application',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => AddApplicationPage(
                                        application: item,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: 'Delete application',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('Delete application?'),
                                      content: Text(
                                        'Are you sure you want to delete ${item.title} at ${item.company}?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(dialogContext)
                                                .pop(false);
                                          },
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: () {
                                            Navigator.of(dialogContext)
                                                .pop(true);
                                          },
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true && context.mounted) {
                                    await context
                                        .read<DashboardCubit>()
                                        .deleteApplication(item.id);

                                    if (!context.mounted) return;

                                    final state =
                                        context.read<DashboardCubit>().state;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.status ==
                                                  DashboardStatus.failure
                                              ? state.errorMessage ??
                                                  'Could not delete application.'
                                              : 'Application deleted successfully.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => const AddApplicationPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add application'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ResumeAnalyzerPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('AI Resume Analyzer'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7768E8),
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(
                    color: Color(0xFF7768E8),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: const Color(0xFF7768E8)),
            const SizedBox(height: 12),
            Text(value,
                style:
                    const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            Text(label,
                style: const TextStyle(color: Color(0xFF9298AA), fontSize: 11)),
          ]),
        ),
      );
}
