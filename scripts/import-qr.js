#!/usr/bin/env node

/**
 * HDC Import Script - Push QR codes from PC to Watch via HDC
 * 
 * Usage:
 *   node scripts/import-qr.js [json-file] [options]
 * 
 * Options:
 *   --device <id>    Target device serial (for multiple connected devices)
 *   --dry-run        Validate JSON without pushing to device
 * 
 * Examples:
 *   node scripts/import-qr.js scripts/qr-data-example.json
 *   node scripts/import-qr.js my-qr-codes.json --device ABC123
 *   node scripts/import-qr.js my-qr-codes.json --dry-run
 * 
 * The JSON file format:
 * {
 *   "items": [
 *     {
 *       "type": "qr",
 *       "contentType": "text|url|wifi",
 *       "content": "...",
 *       "label": "optional label",
 *       "wifiData": { "ssid": "...", "password": "...", "encryption": "WPA", "hidden": false }
 *     }
 *   ]
 * }
 */

const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

// --- Config ---
const REMOTE_DIR = '/data/app/el2/100/com.example.wearosharmonyqr/haps/entry/files/qr_code_storage';
const IMPORT_FILE_NAME = 'import_pending.json';
const VALID_CONTENT_TYPES = ['text', 'url', 'wifi', 'payment'];
const VALID_ENCRYPTION = ['WPA', 'WEP', 'none'];

// --- Helpers ---
function log(msg) {
  console.log('[import-qr] ' + msg);
}

function error(msg) {
  console.error('[import-qr] ERROR: ' + msg);
}

function runHdc(args, options = {}) {
  const cmd = 'hdc ' + args;
  try {
    return execSync(cmd, { encoding: 'utf-8', timeout: 30000, ...options }).trim();
  } catch (e) {
    return null;
  }
}

function findHdc() {
  const result = runHdc('--version');
  if (result) {
    return true;
  }
  return false;
}

// --- Validation ---
function validateItem(item, index) {
  const errors = [];

  if (!item.type || item.type !== 'qr') {
    errors.push('type must be "qr"');
  }

  if (!item.contentType || !VALID_CONTENT_TYPES.includes(item.contentType)) {
    errors.push('contentType must be one of: ' + VALID_CONTENT_TYPES.join(', '));
  }

  if (item.contentType === 'wifi') {
    if (!item.wifiData) {
      errors.push('wifiData is required for wifi contentType');
    } else {
      if (!item.wifiData.ssid) errors.push('wifiData.ssid is required');
      if (!item.wifiData.password && item.wifiData.encryption !== 'none') {
        errors.push('wifiData.password is required when encryption is not "none"');
      }
      if (item.wifiData.encryption && !VALID_ENCRYPTION.includes(item.wifiData.encryption)) {
        errors.push('wifiData.encryption must be one of: ' + VALID_ENCRYPTION.join(', '));
      }
    }
  } else if (item.contentType === 'payment') {
    if (!item.paymentData) {
      errors.push('paymentData is required for payment contentType');
    } else {
      if (!item.paymentData.bankBin) errors.push('paymentData.bankBin is required');
      if (!item.paymentData.accountNo) errors.push('paymentData.accountNo is required');
    }
  } else {
    if (!item.content || !item.content.trim()) {
      errors.push('content is required for ' + item.contentType + ' contentType');
    }
  }

  if (errors.length > 0) {
    error('Item #' + (index + 1) + ' validation failed:');
    errors.forEach(e => error('  - ' + e));
    return false;
  }

  return true;
}

function validateData(data) {
  if (!data || !data.items || !Array.isArray(data.items)) {
    error('Invalid format: must have "items" array');
    return false;
  }

  if (data.items.length === 0) {
    error('No items to import');
    return false;
  }

  let allValid = true;
  data.items.forEach((item, i) => {
    if (!validateItem(item, i)) {
      allValid = false;
    }
  });

  return allValid;
}

// --- Import ---
function pushToDevice(jsonPath, deviceId) {
  const deviceArg = deviceId ? '-t ' + deviceId + ' ' : '';

  // Check device connection
  log('Checking device connection...');
  const listResult = runHdc(deviceArg + 'list targets');
  if (!listResult || listResult.includes('[Empty]')) {
    error('No device connected. Connect device and try again.');
    process.exit(1);
  }
  log('Device found');

  // Get app files directory
  log('Pushing import file to device...');
  const remotePath = REMOTE_DIR + '/' + IMPORT_FILE_NAME;

  const pushResult = runHdc(deviceArg + 'file send "' + jsonPath + '" ' + remotePath);
  if (!pushResult) {
    error('Failed to push file. Trying alternate path...');

    // Try sandbox path
    const altPath = '/data/storage/el2/base/haps/entry/files/' + IMPORT_FILE_NAME;
    const altResult = runHdc(deviceArg + 'file send "' + jsonPath + '" ' + altPath);
    if (!altResult) {
      error('Failed to push file to device. Ensure device is connected and app is installed.');
      process.exit(1);
    }
    log('File pushed to: ' + altPath);
  } else {
    log('File pushed to: ' + remotePath);
  }

  log('Import file pushed successfully!');
  log('');
  log('Next steps:');
  log('  1. Open the QR Code app on your watch');
  log('  2. The app will auto-detect and import the QR codes');
  log('  3. Imported file will be cleaned up automatically');
}

// --- Main ---
function main() {
  const args = process.argv.slice(2);

  if (args.length === 0 || args.includes('--help') || args.includes('-h')) {
    console.log('Usage: node scripts/import-qr.js <json-file> [options]');
    console.log('');
    console.log('Options:');
    console.log('  --device <id>    Target device serial');
    console.log('  --dry-run        Validate JSON without pushing');
    console.log('  --help           Show this help');
    process.exit(0);
  }

  const jsonFile = args[0];
  const dryRun = args.includes('--dry-run');
  const deviceIdx = args.indexOf('--device');
  const deviceId = deviceIdx !== -1 && args[deviceIdx + 1] ? args[deviceIdx + 1] : null;

  // Read JSON file
  const filePath = path.resolve(jsonFile);
  if (!fs.existsSync(filePath)) {
    error('File not found: ' + filePath);
    process.exit(1);
  }

  let data;
  try {
    const raw = fs.readFileSync(filePath, 'utf-8');
    data = JSON.parse(raw);
  } catch (e) {
    error('Failed to parse JSON: ' + e.message);
    process.exit(1);
  }

  // Validate
  log('Validating ' + (data.items ? data.items.length : 0) + ' item(s)...');
  if (!validateData(data)) {
    error('Validation failed. Fix errors and try again.');
    process.exit(1);
  }
  log('Validation passed!');

  if (dryRun) {
    log('Dry run complete. No data pushed to device.');
    process.exit(0);
  }

  // Check HDC
  if (!findHdc()) {
    error('hdc not found. Install HarmonyOS SDK and add hdc to PATH.');
    process.exit(1);
  }

  // Push to device
  pushToDevice(filePath, deviceId);
}

main();
