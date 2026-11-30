import 'package:mtg_table/domain/models.dart';

/// Clés l10n d'un format, dérivées de son nom d'enum :
/// `format_<name>_label`, `format_<name>_detail`, `format_<name>_help`.
/// Cas particulier : twoHeaded -> `format_2hg_*`.
String _formatKey(MatchFormat format, String suffix) {
  final name = format == MatchFormat.twoHeaded ? '2hg' : format.name;
  return 'format_${name}_$suffix';
}

String formatL10nLabel(MatchFormat format) => _formatKey(format, 'label');
String formatL10nDetail(MatchFormat format) => _formatKey(format, 'detail');
String formatL10nHelp(MatchFormat format) => _formatKey(format, 'help');
