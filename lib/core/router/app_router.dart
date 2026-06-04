import 'package:go_router/go_router.dart';
import '../../views/shell/app_shell.dart';
import '../../views/dashboard/dashboard_page.dart';
import '../../views/projects/project_list_page.dart';
import '../../views/projects/project_detail_page.dart';
import '../../views/projects/project_form_page.dart';
import '../../views/progress/progress_page.dart';
import '../../views/workers/worker_list_page.dart';
import '../../views/workers/worker_form_page.dart';
import '../../views/reports/report_list_page.dart';
import '../../views/reports/report_form_page.dart';
import '../../views/reports/report_stats_page.dart';
import '../../views/materials/material_list_page.dart';
import '../../views/materials/material_form_page.dart';
import '../../views/bathroom/bathroom_fixture_page.dart';
import '../../views/toilets/toilet_distance_page.dart';
import '../../views/photos/photo_gallery_page.dart';
import '../../views/expenses/expense_page.dart';
import '../../views/todos/todo_page.dart';
import '../../views/todos/todo_form_page.dart';
import '../../views/search/search_page.dart';
import '../../views/profile/profile_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'dashboard',
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: '/projects',
          name: 'projects',
          builder: (context, state) => const ProjectListPage(),
        ),
        GoRoute(
          path: '/reports',
          name: 'reports',
          builder: (context, state) => const ReportListPage(),
        ),
        GoRoute(
          path: '/materials',
          name: 'materials',
          builder: (context, state) => const MaterialListPage(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    ),
    // Detail routes (outside shell for full-screen views)
    GoRoute(
      path: '/projects/add',
      name: 'project-add',
      builder: (context, state) => const ProjectFormPage(),
    ),
    GoRoute(
      path: '/projects/:id',
      name: 'project-detail',
      builder: (context, state) => ProjectDetailPage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/edit',
      name: 'project-edit',
      builder: (context, state) => ProjectFormPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/progress',
      name: 'project-progress',
      builder: (context, state) => ProgressPage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/workers',
      name: 'project-workers',
      builder: (context, state) => WorkerListPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/todos',
      name: 'project-todos',
      builder: (context, state) => TodoPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/photos',
      name: 'project-photos',
      builder: (context, state) => PhotoGalleryPage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/expenses',
      name: 'project-expenses',
      builder: (context, state) => ExpensePage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/materials',
      name: 'project-materials',
      builder: (context, state) => MaterialListPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/bathroom',
      name: 'project-bathroom',
      builder: (context, state) => BathroomFixturePage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/toilets',
      name: 'project-toilets',
      builder: (context, state) => ToiletDistancePage(
        projectId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/projects/:id/reports',
      name: 'project-reports',
      builder: (context, state) => ReportListPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/reports/add',
      name: 'project-report-add',
      builder: (context, state) => ReportFormPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/projects/:id/materials/add',
      name: 'project-material-add',
      builder: (context, state) => MaterialFormPage(
        projectId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/workers/add',
      name: 'worker-add',
      builder: (context, state) => const WorkerFormPage(),
    ),
    GoRoute(
      path: '/workers/:id/edit',
      name: 'worker-edit',
      builder: (context, state) => WorkerFormPage(
        workerId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/reports/add',
      name: 'report-add',
      builder: (context, state) => const ReportFormPage(),
    ),
    GoRoute(
      path: '/reports/:id/edit',
      name: 'report-edit',
      builder: (context, state) => ReportFormPage(
        reportId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/reports/stats',
      name: 'report-stats',
      builder: (context, state) => const ReportStatsPage(),
    ),
    GoRoute(
      path: '/materials/add',
      name: 'material-add',
      builder: (context, state) => const MaterialFormPage(),
    ),
    GoRoute(
      path: '/materials/:id/edit',
      name: 'material-edit',
      builder: (context, state) => MaterialFormPage(
        materialId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/todos',
      name: 'todos',
      builder: (context, state) => const TodoPage(),
    ),
    GoRoute(
      path: '/todos/add',
      name: 'todo-add',
      builder: (context, state) => const TodoFormPage(),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      builder: (context, state) => const SearchPage(),
    ),
  ],
);
