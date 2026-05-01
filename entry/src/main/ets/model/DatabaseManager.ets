import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'DatabaseManager';
const DOMAIN = 0x0001;

const STORE_CONFIG: relationalStore.StoreConfig = {
  name: 'tal2fa.db',
  securityLevel: relationalStore.SecurityLevel.S1
};

const SQL_CREATE_TABLE: string =
  'CREATE TABLE IF NOT EXISTS app_config (key TEXT PRIMARY KEY, value TEXT)';

export class DatabaseManager {
  private static instance: DatabaseManager;
  private rdbStore: relationalStore.RdbStore | null = null;

  static getInstance(): DatabaseManager {
    if (DatabaseManager.instance === undefined) {
      DatabaseManager.instance = new DatabaseManager();
    }
    return DatabaseManager.instance;
  }

  async initDb(context: Context): Promise<void> {
    if (this.rdbStore !== null) {
      return;
    }
    try {
      this.rdbStore = await relationalStore.getRdbStore(context, STORE_CONFIG);
      await this.rdbStore.executeSql(SQL_CREATE_TABLE);
      hilog.info(DOMAIN, TAG, 'Database initialized successfully');
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `Failed to init DB. Code:${e.code}, message:${e.message}`);
    }
  }

  async getAgreementStatus(): Promise<boolean> {
    if (this.rdbStore === null) {
      return false;
    }
    try {
      let predicates = new relationalStore.RdbPredicates('app_config');
      predicates.equalTo('key', 'agreement_accepted');
      let resultSet = await this.rdbStore.query(predicates, ['value']);
      if (resultSet.goToFirstRow()) {
        let value = resultSet.getString(resultSet.getColumnIndex('value'));
        resultSet.close();
        return value === '1';
      }
      resultSet.close();
      return false;
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `Failed to query agreement. Code:${e.code}, message:${e.message}`);
      return false;
    }
  }

  async setAgreementStatus(accepted: boolean): Promise<void> {
    if (this.rdbStore === null) {
      return;
    }
    let value: string = accepted ? '1' : '0';
    let valueBucket: relationalStore.ValuesBucket = {
      key: 'agreement_accepted',
      value: value
    };
    try {
      await this.rdbStore.insert('app_config', valueBucket, relationalStore.ConflictResolution.ON_CONFLICT_REPLACE);
      hilog.info(DOMAIN, TAG, `Agreement status set to ${accepted}`);
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `Failed to set agreement. Code:${e.code}, message:${e.message}`);
    }
  }
}
