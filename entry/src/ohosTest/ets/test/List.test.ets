import { hilog } from '@kit.PerformanceAnalysisKit';
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';

export default function listTest() {
  describe('ActsListTest', () => {
    it('testListConsumeStart_0100', 0, async (done: Function) => {
      hilog.info(0x0000, 'testTag', '%{public}s', 'list test start');
      done();
    });
  });
}
