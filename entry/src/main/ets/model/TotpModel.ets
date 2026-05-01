import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'TotpModel';
const DOMAIN = 0x0003;

const STORE_CONFIG: relationalStore.StoreConfig = {
  name: 'tal2fa.db',
  securityLevel: relationalStore.SecurityLevel.S1
};

const SQL_CREATE_TABLE: string =
  'CREATE TABLE IF NOT EXISTS totp_accounts (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'name TEXT NOT NULL, ' +
  'issuer TEXT DEFAULT "", ' +
  'secret TEXT NOT NULL, ' +
  'algorithm INTEGER NOT NULL DEFAULT 0, ' +
  'digits INTEGER NOT NULL DEFAULT 6, ' +
  'period INTEGER NOT NULL DEFAULT 30' +
  ')';

const BASE32_ALPHABET: string = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
const BASE32_PADDING: string = '=';

export enum TotpAlgorithm {
  SHA1 = 0,
  SHA256 = 1,
  SHA512 = 2
}

export class TotpAccount {
  id: number = 0;
  name: string = '';
  issuer: string = '';
  secret: string = '';
  algorithm: TotpAlgorithm = TotpAlgorithm.SHA1;
  digits: number = 6;
  period: number = 30;
}

function getAlgorithmName(alg: TotpAlgorithm): string {
  if (alg === TotpAlgorithm.SHA256) {
    return 'SHA256';
  }
  if (alg === TotpAlgorithm.SHA512) {
    return 'SHA512';
  }
  return 'SHA1';
}

function getHmacAlgName(alg: TotpAlgorithm): string {
  if (alg === TotpAlgorithm.SHA256) {
    return 'HMAC|SHA256';
  }
  if (alg === TotpAlgorithm.SHA512) {
    return 'HMAC|SHA512';
  }
  return 'HMAC|SHA1';
}

function charToBase32Value(c: string): number {
  let code: number = c.charCodeAt(0);
  if (code >= 65 && code <= 90) {
    return code - 65;
  }
  if (code >= 50 && code <= 55) {
    return code - 24;
  }
  if (code >= 97 && code <= 122) {
    return code - 97;
  }
  return -1;
}

export function base32Decode(input: string): Uint8Array {
  let cleaned: string = '';
  for (let i = 0; i < input.length; i++) {
    let c: string = input.charAt(i);
    if (c !== BASE32_PADDING && c !== ' ' && c !== '-') {
      cleaned = cleaned + c;
    }
  }
  let output: number[] = [];
  let buffer: number = 0;
  let bitsLeft: number = 0;
  for (let i = 0; i < cleaned.length; i++) {
    let val: number = charToBase32Value(cleaned.charAt(i));
    if (val < 0) {
      continue;
    }
    buffer = (buffer << 5) | val;
    bitsLeft = bitsLeft + 5;
    if (bitsLeft >= 8) {
      bitsLeft = bitsLeft - 8;
      output.push((buffer >> bitsLeft) & 0xFF);
    }
  }
  return new Uint8Array(output);
}

export function computeHmac(
  secret: Uint8Array,
  message: Uint8Array,
  algorithm: TotpAlgorithm
): Uint8Array {
  let keyData: Uint8Array = secret;
  if (keyData.length < 20) {
    let padded: number[] = [];
    for (let i = 0; i < keyData.length; i++) {
      padded.push(keyData[i]);
    }
    while (padded.length < 20) {
      padded.push(0);
    }
    keyData = new Uint8Array(padded);
  }
  let mac: cryptoFramework.Mac = cryptoFramework.createMac(getAlgorithmName(algorithm));
  let keyGenerator: cryptoFramework.SymKeyGenerator =
    cryptoFramework.createSymKeyGenerator(getHmacAlgName(algorithm));
  let keyBlob: cryptoFramework.DataBlob = { data: keyData };
  let symKey: cryptoFramework.SymKey = keyGenerator.convertKeySync(keyBlob);
  mac.initSync(symKey);
  mac.updateSync({ data: message });
  let result: cryptoFramework.DataBlob = mac.doFinalSync();
  return result.data;
}

export function dynamicTruncation(hmacResult: Uint8Array): number {
  let offset: number = hmacResult[hmacResult.length - 1] & 0x0F;
  let binary: number =
    ((hmacResult[offset] & 0x7F) << 24) |
    ((hmacResult[offset + 1] & 0xFF) << 16) |
    ((hmacResult[offset + 2] & 0xFF) << 8) |
    (hmacResult[offset + 3] & 0xFF);
  return binary;
}

export class TotpDebug {
  secretRaw: string = '';
  keyLen: number = 0;
  nowSec: number = 0;
  counter: number = 0;
  counterHex: string = '';
  hmacHex: string = '';
  hmacLen: number = 0;
  offset: number = 0;
  truncated: number = 0;
  otp: number = 0;
  code: string = '';
}

export function generateTotpDebug(
  secret: string,
  algorithm: TotpAlgorithm,
  digits: number,
  period: number
): TotpDebug {
  let dbg: TotpDebug = new TotpDebug();
  dbg.secretRaw = secret;
  let keyBytes: Uint8Array = base32Decode(secret);
  dbg.keyLen = keyBytes.length;
  dbg.nowSec = Math.floor(Date.now() / 1000);
  dbg.counter = Math.floor(dbg.nowSec / period);
  let counterBytes: Uint8Array = integerToBytesBigEndian(dbg.counter);
  dbg.counterHex = bytesToHex(counterBytes);
  let hmacResult: Uint8Array = computeHmac(keyBytes, counterBytes, algorithm);
  dbg.hmacHex = bytesToHex(hmacResult);
  dbg.hmacLen = hmacResult.length;
  dbg.offset = hmacResult[hmacResult.length - 1] & 0x0F;
  dbg.truncated = dynamicTruncation(hmacResult);
  dbg.otp = dbg.truncated % Math.pow(10, digits);
  let otpStr: string = dbg.otp.toString();
  while (otpStr.length < digits) {
    otpStr = '0' + otpStr;
  }
  dbg.code = otpStr;
  return dbg;
}

export function generateTotp(
  secret: string,
  algorithm: TotpAlgorithm,
  digits: number,
  period: number
): string {
  return generateTotpDebug(secret, algorithm, digits, period).code;
}

function bytesToHex(bytes: Uint8Array): string {
  let hex: string = '';
  let chars: string = '0123456789ABCDEF';
  for (let i = 0; i < bytes.length; i++) {
    let b: number = bytes[i];
    hex = hex + chars.charAt((b >> 4) & 0xF) + chars.charAt(b & 0xF);
  }
  return hex;
}

export function getRemainingSeconds(period: number): number {
  let nowSec: number = Math.floor(Date.now() / 1000);
  let elapsed: number = nowSec % period;
  return period - elapsed;
}

export function getProgress(period: number): number {
  let nowSec: number = Math.floor(Date.now() / 1000);
  return (nowSec % period) / period;
}

function integerToBytesBigEndian(value: number): Uint8Array {
  let bytes: number[] = [0, 0, 0, 0, 0, 0, 0, 0];
  let remaining: number = value;
  for (let i = 7; i >= 0; i--) {
    bytes[i] = remaining % 256;
    remaining = Math.floor(remaining / 256);
  }
  return new Uint8Array(bytes);
}

export class TotpAccountManager {
  private static instance: TotpAccountManager;
  private rdbStore: relationalStore.RdbStore | null = null;
  private initialized: boolean = false;

  static getInstance(): TotpAccountManager {
    if (TotpAccountManager.instance === undefined) {
      TotpAccountManager.instance = new TotpAccountManager();
    }
    return TotpAccountManager.instance;
  }

  async initDb(context: Context): Promise<void> {
    if (this.initialized && this.rdbStore !== null) {
      return;
    }
    try {
      this.rdbStore = await relationalStore.getRdbStore(context, STORE_CONFIG);
      await this.rdbStore.executeSql(SQL_CREATE_TABLE);
      this.initialized = true;
      hilog.info(DOMAIN, TAG, 'TotpAccountManager initialized');
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `initDb failed. Code:${e.code}, message:${e.message}`);
    }
  }

  private accountFromRow(row: relationalStore.ValuesBucket): TotpAccount {
    let account: TotpAccount = new TotpAccount();
    account.id = row.id as number;
    account.name = row.name as string;
    account.issuer = row.issuer as string;
    account.secret = row.secret as string;
    account.algorithm = row.algorithm as number;
    account.digits = row.digits as number;
    account.period = row.period as number;
    return account;
  }

  async addAccount(account: TotpAccount): Promise<number> {
    if (this.rdbStore === null) {
      return -1;
    }
    let bucket: relationalStore.ValuesBucket = {
      name: account.name,
      issuer: account.issuer,
      secret: account.secret,
      algorithm: account.algorithm,
      digits: account.digits,
      period: account.period
    };
    try {
      let rowId: number = await this.rdbStore.insert('totp_accounts', bucket);
      return rowId;
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `addAccount failed. Code:${e.code}, message:${e.message}`);
      return -1;
    }
  }

  async updateAccount(id: number, account: TotpAccount): Promise<void> {
    if (this.rdbStore === null) {
      return;
    }
    let bucket: relationalStore.ValuesBucket = {
      name: account.name,
      issuer: account.issuer,
      secret: account.secret,
      algorithm: account.algorithm,
      digits: account.digits,
      period: account.period
    };
    let predicates = new relationalStore.RdbPredicates('totp_accounts');
    predicates.equalTo('id', id);
    try {
      await this.rdbStore.update(bucket, predicates);
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `updateAccount failed. Code:${e.code}, message:${e.message}`);
    }
  }

  async deleteAccount(id: number): Promise<void> {
    if (this.rdbStore === null) {
      return;
    }
    let predicates = new relationalStore.RdbPredicates('totp_accounts');
    predicates.equalTo('id', id);
    try {
      await this.rdbStore.delete(predicates);
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `deleteAccount failed. Code:${e.code}, message:${e.message}`);
    }
  }

  async getAllAccounts(): Promise<TotpAccount[]> {
    let accounts: TotpAccount[] = [];
    if (this.rdbStore === null) {
      return accounts;
    }
    try {
      let predicates = new relationalStore.RdbPredicates('totp_accounts');
      predicates.orderByAsc('id');
      let resultSet = await this.rdbStore.query(predicates);
      while (resultSet.goToNextRow()) {
        let row: relationalStore.ValuesBucket = resultSet.getRow();
        accounts.push(this.accountFromRow(row));
      }
      resultSet.close();
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `getAllAccounts failed. Code:${e.code}, message:${e.message}`);
    }
    return accounts;
  }

  async getAccount(id: number): Promise<TotpAccount | null> {
    if (this.rdbStore === null) {
      return null;
    }
    try {
      let predicates = new relationalStore.RdbPredicates('totp_accounts');
      predicates.equalTo('id', id);
      let resultSet = await this.rdbStore.query(predicates);
      if (resultSet.goToFirstRow()) {
        let row: relationalStore.ValuesBucket = resultSet.getRow();
        resultSet.close();
        return this.accountFromRow(row);
      }
      resultSet.close();
      return null;
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `getAccount failed. Code:${e.code}, message:${e.message}`);
      return null;
    }
  }

  async getAccountsByIssuer(issuer: string): Promise<TotpAccount[]> {
    let accounts: TotpAccount[] = [];
    if (this.rdbStore === null) {
      return accounts;
    }
    try {
      let predicates = new relationalStore.RdbPredicates('totp_accounts');
      predicates.equalTo('issuer', issuer);
      predicates.orderByAsc('name');
      let resultSet = await this.rdbStore.query(predicates);
      while (resultSet.goToNextRow()) {
        let row: relationalStore.ValuesBucket = resultSet.getRow();
        accounts.push(this.accountFromRow(row));
      }
      resultSet.close();
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `getAccountsByIssuer failed. Code:${e.code}, message:${e.message}`);
    }
    return accounts;
  }
}
