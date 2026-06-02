/**
 * Simple logging utility - Lite ArkTS compatible
 * Replaces enum with const object
 */

// Replace enum with const (Lite ArkTS doesn't support enum)
const LogLevel = {
  DEBUG: 0,
  INFO: 1,
  WARN: 2,
  ERROR: 3
} as const;

export class Logger {
  private static enabled = true;
  private static minLevel = LogLevel.DEBUG;

  static enable(): void {
    this.enabled = true;
  }

  static disable(): void {
    this.enabled = false;
  }

  static debug(tag: string, message: string): void {
    if (this.enabled && this.minLevel <= LogLevel.DEBUG) {
      console.debug('[' + tag + '] ' + message);
    }
  }

  static info(tag: string, message: string): void {
    if (this.enabled && this.minLevel <= LogLevel.INFO) {
      console.info('[' + tag + '] ' + message);
    }
  }

  static warn(tag: string, message: string): void {
    if (this.enabled && this.minLevel <= LogLevel.WARN) {
      console.warn('[' + tag + '] ' + message);
    }
  }

  static error(tag: string, message: string): void {
    if (this.enabled && this.minLevel <= LogLevel.ERROR) {
      console.error('[' + tag + '] ' + message);
    }
  }
}
