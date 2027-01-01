import 'package:pfp_printer/pfp_printer.dart' show GiftTier;

/// M2-only visual input. Production PrintJobs continue to come from M1.
enum SyntheticPrintJobKind { free, gift }

class SyntheticPrintJob {
  const SyntheticPrintJob({
    required this.id,
    required this.kind,
    required this.templateId,
    this.giftTier,
  }) : assert(
          (kind == SyntheticPrintJobKind.gift) == (giftTier != null),
          'Only synthetic Gift jobs have a Gift tier.',
        );

  final String id;
  final SyntheticPrintJobKind kind;
  final String templateId;
  final GiftTier? giftTier;

  bool get isSynthetic => true;

  /// A synthetic identifier is never a replacement for a verified commonMsgId.
  bool get commonMsgIdVerified => false;

  Map<String, Object?> toJson() => {
        'source': 'synthetic',
        'id': id,
        'kind': kind.name,
        'templateId': templateId,
        'giftTier': giftTier?.name,
        'commonMsgIdVerified': false,
      };
}
