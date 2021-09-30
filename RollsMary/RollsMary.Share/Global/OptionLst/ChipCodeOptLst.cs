using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    /// <summary>
    /// sp:  spq.GetLookUp
    /// UNION SELECT 'CHIPCODE' AS wType, wChipCode AS wCode,ROW_NUMBER() OVER(ORDER BY wChipCode) AS wSeqNo, wCName AS wTitle...
    /// FROM dbo.mChip
    /// </summary>
    public class ChipCodeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ChipCodeOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("MCHIP", false);
            }

            if (__lst.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Models.Option() { Key = "", Title = Lang.global_txtSelectAll });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}