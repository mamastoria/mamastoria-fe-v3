import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum JobStatus {
  pending, // Initial status when comic is created
  processing,
  idle,
  completed,
  queued,
  cancelled,
  failed,
  partiallyFailed,
  published,
  storyGenerated,
  processingIdea,
  // New statuses for draft review workflow
  generatingScript,
  scriptReady, // Draft is ready for user review/edit
  scriptFailed,
  rendering, // User approved, images being generated
  renderFailed,
}
