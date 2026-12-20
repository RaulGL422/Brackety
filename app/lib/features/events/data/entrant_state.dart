enum EntrantStage { waiting, playing, finished }

/// Where a grouped participant stands. [position]: in their group, so far or final; 0 while they
/// wait.
typedef EntrantState = ({EntrantStage stage, int position, bool disqualified});

EntrantState entrantStateFromJson(Map<String, dynamic> json) => (
  stage: EntrantStage.values.byName((json['state'] as String).toLowerCase()),
  position: json['position'] as int,
  disqualified: json['disqualified'] as bool,
);
