import 'package:flutter/material.dart';
import 'package:mtg_table/domain/player_profile.dart';
import 'package:mtg_table/theme/app_theme.dart';
import 'package:mtg_table/l10n/tt.dart';
import 'package:mtg_table/domain/models.dart';

Future<PlayerProfile?> showPickProfileSheet(
  BuildContext context,
  List<PlayerProfile> profiles,
) {
  return showModalBottomSheet<PlayerProfile>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tt('profile_pick_title'),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              if (profiles.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      tt('profile_empty'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: profiles.length,
                    itemBuilder: (context, index) {
                      final profile = profiles[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: playerColor(profile.color),
                          child: Text(
                            playerInitial(profile.name),
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        title: Text(displayPlayerName(profile.name)),
                        subtitle: Text(
                          profile.commanders.isEmpty
                              ? tt('profile_no_commander')
                              : profile.commanders.join(' · '),
                        ),
                        onTap: () => Navigator.pop(context, profile),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool> confirmSaveProfile(
  BuildContext context, {
  required String name,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tt('profile_save_confirm_title')),
      content: Text(
        tt('d_enregistre_couleur_commandants_art_pour__92b3ec', {'v0': name}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tt('bar_undo')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sauver'),
        ),
      ],
    ),
  );
  return result == true;
}
