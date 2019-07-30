using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditControlContactLabelLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_Select = new List<Option>();

        static CreditControlContactLabelLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("CCCONTACTLABEL", false, 'N');
                __lst_Select = Func.Get_ValueSource("CCCONTACTLABEL", false);
            }
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_Select { get { return __lst_Select; } }
    }
}