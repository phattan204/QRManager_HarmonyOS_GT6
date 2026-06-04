import fileFs from '@ohos.file.fs';
import { QRType, QRCodeItem, QRCodeCreateParams, QRCodeUpdateParams } from '../models/QRCodeItem';
import { Logger } from '../utils/Logger';
import { Context } from '@kit.AbilityKit';

const TAG = 'DatabaseService';

/**
 * Local storage service using @ohos.file.fs (Lite ArkTS compatible)
 * Persists QR codes as a JSON file — replaces deprecated @ohos.data.storage
 */
export class DatabaseService {
  private static instance: DatabaseService;
  private filePath: string = '';
  private items: QRCodeItem[] = [];

  private constructor() {}

  static getInstance(): DatabaseService {
    if (!DatabaseService.instance) {
      DatabaseService.instance = new DatabaseService();
    }
    return DatabaseService.instance;
  }

  initialize(context: Context): void {
    try {
      const dir = context.filesDir + '/qr_code_storage';
      // Ensure directory exists
      try {
        fileFs.accessSync(dir);
      } catch (e) {
        fileFs.mkdirSync(dir);
      }
      this.filePath = dir + '/qr_codes.json';
      this.loadFromStorage();
      Logger.info(TAG, 'Database initialized');
    } catch (error) {
      Logger.error(TAG, 'Initialize failed: ' + error);
    }
  }

  private loadFromStorage(): void {
    if (!this.filePath) return;

    try {
      fileFs.accessSync(this.filePath);
    } catch (e) {
      this.items = [];
      return;
    }

    try {
      const file = fileFs.openSync(this.filePath, fileFs.OpenMode.READ_ONLY);
      const stat = fileFs.statSync(this.filePath);
      const buf = new ArrayBuffer(stat.size);
      fileFs.readSync(file.fd, buf);
      fileFs.closeSync(file);

      const text = this.arrayBufferToString(buf);
      this.items = JSON.parse(text);
      Logger.info(TAG, 'Loaded ' + this.items.length + ' items');
    } catch (error) {
      Logger.error(TAG, 'Load failed: ' + error);
      this.items = [];
    }
  }

  private saveToStorage(): void {
    if (!this.filePath) return;

    try {
      const json = JSON.stringify(this.items);
      const file = fileFs.openSync(this.filePath, fileFs.OpenMode.WRITE_ONLY | fileFs.OpenMode.CREATE | fileFs.OpenMode.TRUNC);
      fileFs.writeSync(file.fd, json);
      fileFs.closeSync(file);
      Logger.debug(TAG, 'Saved ' + this.items.length + ' items');
    } catch (error) {
      Logger.error(TAG, 'Save failed: ' + error);
    }
  }

  getAll(): QRCodeItem[] {
    return this.items.slice().sort((a, b) => b.updatedAt - a.updatedAt);
  }

  getById(id: string): QRCodeItem | undefined {
    return this.items.find(item => item.id === id);
  }

  create(params: QRCodeCreateParams): QRCodeItem {
    const now = Date.now();
    const newItem: QRCodeItem = {
      id: this.generateId(),
      type: params.type,
      contentType: params.contentType,
      content: params.content,
      label: params.label,
      createdAt: now,
      updatedAt: now,
      scanCount: 0,
      favorite: false,
      wifiData: params.wifiData,
      paymentData: params.paymentData
    };

    this.items.push(newItem);
    this.saveToStorage();
    Logger.info(TAG, 'Created item: ' + newItem.id);
    return newItem;
  }

  update(id: string, updates: QRCodeUpdateParams): QRCodeItem | undefined {
    const index = this.items.findIndex(item => item.id === id);
    if (index === -1) return undefined;

    const existing = this.items[index];
    const updated: QRCodeItem = {
      id: existing.id,
      type: updates.type !== undefined ? updates.type : existing.type,
      contentType: updates.contentType !== undefined ? updates.contentType : existing.contentType,
      content: updates.content !== undefined ? updates.content : existing.content,
      label: updates.label !== undefined ? updates.label : existing.label,
      createdAt: existing.createdAt,
      updatedAt: Date.now(),
      favorite: updates.favorite !== undefined ? updates.favorite : existing.favorite,
      scanCount: updates.scanCount !== undefined ? updates.scanCount : existing.scanCount,
      wifiData: updates.wifiData !== undefined ? updates.wifiData : existing.wifiData,
      paymentData: updates.paymentData !== undefined ? updates.paymentData : existing.paymentData
    };

    this.items[index] = updated;
    this.saveToStorage();
    Logger.info(TAG, 'Updated item: ' + id);
    return updated;
  }

  delete(id: string): boolean {
    const index = this.items.findIndex(item => item.id === id);
    if (index === -1) return false;

    this.items.splice(index, 1);
    this.saveToStorage();
    Logger.info(TAG, 'Deleted item: ' + id);
    return true;
  }

  incrementScanCount(id: string): void {
    const item = this.getById(id);
    if (item) {
      this.update(id, { scanCount: item.scanCount + 1 });
    }
  }

  toggleFavorite(id: string): QRCodeItem | undefined {
    const item = this.getById(id);
    if (item) {
      return this.update(id, { favorite: !item.favorite });
    }
    return undefined;
  }

  search(query: string): QRCodeItem[] {
    const lowerQuery = query.toLowerCase();
    return this.getAll().filter(item =>
      (item.label && item.label.toLowerCase().includes(lowerQuery)) ||
      item.content.toLowerCase().includes(lowerQuery) ||
      item.contentType.toLowerCase().includes(lowerQuery)
    );
  }

  getFavorites(): QRCodeItem[] {
    return this.getAll().filter(item => item.favorite);
  }

  clear(): void {
    this.items = [];
    this.saveToStorage();
    Logger.info(TAG, 'Database cleared');
  }

  getCount(): number {
    return this.items.length;
  }

  /**
   * Import QR codes from a JSON file pushed via HDC
   * File format: { "items": [ { type, contentType, content, label?, wifiData? } ] }
   * After import, the file is deleted to prevent re-import
   */
  importFromFile(context: Context): number {
    const importPath = context.filesDir + '/import_pending.json';
    let imported = 0;

    try {
      fileFs.accessSync(importPath);
    } catch (e) {
      Logger.debug(TAG, 'No import file found');
      return 0;
    }

    try {
      const file = fileFs.openSync(importPath, fileFs.OpenMode.READ_ONLY);
      const stat = fileFs.statSync(importPath);
      const buf = new ArrayBuffer(stat.size);
      fileFs.readSync(file.fd, buf);
      fileFs.closeSync(file);

      const text = this.arrayBufferToString(buf);
      const data = JSON.parse(text);

      if (data && data.items && Array.isArray(data.items)) {
        for (let i = 0; i < data.items.length; i++) {
          const item = data.items[i];
          if (item.contentType && (item.content || item.wifiData || item.paymentData)) {
            this.create({
              type: item.type || QRType.QR_CODE,
              contentType: item.contentType,
              content: item.content || '',
              label: item.label,
              wifiData: item.wifiData,
              paymentData: item.paymentData
            });
            imported++;
          }
        }
      }

      // Clean up import file
      try {
        fileFs.unlinkSync(importPath);
      } catch (e) {
        Logger.warn(TAG, 'Could not delete import file: ' + e);
      }

      Logger.info(TAG, 'Imported ' + imported + ' item(s) from file');
    } catch (error) {
      Logger.warn(TAG, 'Import file read failed: ' + error);
    }

    return imported;
  }

  private generateId(): string {
    return Date.now().toString() + '-' + Math.random().toString(36).substring(2, 11);
  }

  private arrayBufferToString(buf: ArrayBuffer): string {
    const bytes = new Uint8Array(buf);
    let result = '';
    for (let i = 0; i < bytes.length; i++) {
      result += String.fromCharCode(bytes[i]);
    }
    return result;
  }
}
