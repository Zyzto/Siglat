import 'log_file_store_base.dart';

/// Web / non-IO factory — memory only.
LogFileStore createPlatformLogFileStore({bool useIsolate = true}) {
  return MemoryLogFileStore();
}
