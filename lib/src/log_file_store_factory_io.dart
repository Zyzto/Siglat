export 'log_file_store_io.dart' show QueuedLogFileStore;
export 'log_file_store_isolate.dart' show IsolateLogFileStore;

import 'log_file_store_base.dart';
import 'log_file_store_io.dart';
import 'log_file_store_isolate.dart';

/// Create the default IO-platform store.
LogFileStore createPlatformLogFileStore({bool useIsolate = true}) {
  if (useIsolate) {
    return IsolateLogFileStore();
  }
  return QueuedLogFileStore();
}
