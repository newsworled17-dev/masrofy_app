import '../domain/dashboard_models.dart';

const demoDashboardSnapshot = DashboardSnapshot(
  userName: 'إبراهيم',
  monthLabel: 'أبريل 2026',
  monthlyIncome: 15000,
  fixedCommitments: 5200,
  plannedSaving: 3200,
  spentSoFar: 1200,
  daysRemaining: 17,
  daysInCycle: 30,
  cycleDay: 13,
  savingsGoal: SavingsGoalPreview(
    title: 'صندوق الطوارئ',
    currentAmount: 7800,
    targetAmount: 12000,
    nextStep: 'حافظ على 318 جنيه كحد يومي هذا الأسبوع',
  ),
  advice: AdvicePreview(
    eyebrow: 'نصيحة اليوم',
    title: 'المواصلات أعلى من المعتاد',
    reason: 'لو قللتها 45 جنيه يوميا ستزيد فرصة الوصول لهدف الشهر.',
  ),
  recentExpenses: [
    ExpensePreview(
      title: 'مواصلات',
      meta: 'اليوم، 9:10 صباحا',
      amount: 85,
      status: 'داخل الخطة',
    ),
    ExpensePreview(
      title: 'قهوة وشغل',
      meta: 'أمس، 6:20 مساء',
      amount: 120,
      status: 'قابل للتقليل',
      tone: ExpenseTone.warning,
    ),
    ExpensePreview(
      title: 'بقالة',
      meta: 'أمس، 2:35 ظهرا',
      amount: 260,
      status: 'أساسي',
      tone: ExpenseTone.success,
    ),
  ],
);
