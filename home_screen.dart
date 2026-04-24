// lib/ui/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../data/models/models.dart';
import '../../state/providers.dart';
import '../../state/session_notifier.dart';
import '../widgets/accessible_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(sessionRepositoryProvider);
    final sessions = repo.listRecent();

    return AppShell(
      title: AppStrings.homeTitle,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LargeActionButton(
              icon: Icons.camera_alt,
              label: AppStrings.homeQuickSession,
              hint: 'التقاط صورة لورقة الأسئلة بالكاميرا',
              onPressed: () => context.push(AppRoutes.capture),
            ),
            const SizedBox(height: AppSizes.s3),
            LargeActionButton(
              icon: Icons.folder_open,
              label: AppStrings.homeFileSession,
              hint: 'اختيار ملف صورة أو PDF من الجهاز',
              isPrimary: false,
              onPressed: () => context.push(AppRoutes.capture),
            ),
            const SizedBox(height: AppSizes.s5),
            Semantics(
              header: true,
              child: Text(
                AppStrings.homeRecent,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: AppSizes.s2),
            Expanded(
              child: sessions.isEmpty
                  ? Center(
                      child: Text(
                        AppStrings.homeNoSessions,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.separated(
                      itemCount: sessions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s2),
                      itemBuilder: (context, i) => _SessionTile(session: sessions[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionTile extends ConsumerWidget {
  final Session session;
  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateStr = intl.DateFormat('yyyy-MM-dd HH:mm').format(session.updatedAt);
    final answered = session.answeredCount;
    final total = session.questions.length;
    final semanticsLabel =
        '${session.title}، $dateStr، تم الإجابة على $answered من $total';

    return Semantics(
      button: true,
      label: semanticsLabel,
      hint: 'اضغط لفتح الجلسة',
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          onTap: () async {
            await ref.read(sessionNotifierProvider.notifier).openById(session.id);
            if (context.mounted) context.push(AppRoutes.reader);
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s4),
            child: Row(
              children: [
                const Icon(Icons.description_outlined, size: 32),
                const SizedBox(width: AppSizes.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSizes.s1),
                      Text(
                        '$dateStr  •  $answered / $total',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
