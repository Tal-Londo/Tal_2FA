import { hilog } from '@kit.PerformanceAnalysisKit';
import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';

export default function abilityTest() {
  describe('ActsAbilityTest', () => {
    it('testAbilityConsumeStart_0100', 0, async (done: Function) => {
      hilog.info(0x0000, 'testTag', '%{public}s', 'entry test start');
      done();
    });
  });
}
