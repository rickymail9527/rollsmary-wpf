using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CompRollComboLst {
        private static List<RollComboModel> __clst = new List<RollComboModel>();
        private static List<RollComboModel> __clstAll = new List<RollComboModel>();

        static CompRollComboLst() {
            if (SysInfo.vwCountry.Count > 0 && __clst.Count == 0) {
                __clst = SysInfo.RollCombo;
            }

            if (__clst.Count > 0 && __clstAll.Count == 0) {
                __clstAll.Add(new RollComboModel() { wCompNo = 0, wChipCode = "", wCurrCode = "", wRollCombo = "", wRollComboCName = "" });
                __clstAll.AddRange(__clst);
            }
        }

        public static List<RollComboModel> CompRollCombos { get { return __clst; } }

        public static List<RollComboModel> CompRollCombosAll { get { return __clstAll; } }
    }
}