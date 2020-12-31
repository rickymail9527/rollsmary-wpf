using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class EasyBetCapitalTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static EasyBetCapitalTypeOptLst() {
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtEasyBetTypeCash });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.txtEasyBetTypeIOU });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
