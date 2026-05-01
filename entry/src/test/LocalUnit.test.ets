import { describe, it } from '@ohos/hypium';

export default function localUnitTest() {
  describe('LocalUnitTest', () => {
    it('testLocalUnit_0100', 0, () => {
      expect(1).assertEqual(1);
    });
  });
}
