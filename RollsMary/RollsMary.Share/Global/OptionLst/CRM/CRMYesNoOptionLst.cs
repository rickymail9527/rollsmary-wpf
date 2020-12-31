using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMYesNoOptionLst {
        private static List<Option> __lst = new List<Option>();

        static CRMYesNoOptionLst() {
            __lst.Add(new Option() { Key = "Y", Title = RollsMary.Share.Resources.Lang.global_txtYes });
            __lst.Add(new Option() { Key = "N", Title = RollsMary.Share.Resources.Lang.global_txtNo });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}