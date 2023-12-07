using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetCapitalTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelebetCapitalTypeOptLst() {

            __lst.Add(new Option() { Key = "C", Title = Lang.typeBPlayCapital_CASH });
            __lst.Add(new Option() { Key = "I", Title = Lang.typeBPlayCapital_IOU });
            __lst.Add(new Option() { Key = "CI", Title = Lang.txtCreditCapital });
            __lst.Add(new Option() { Key = "S", Title = Lang.typeBPlayCapital_CAPITAL });
            __lst.Add(new Option() { Key = "M", Title = Lang.typeBPlayCapital_MTH });
        }

        public static List<Option> Options_Comm { get { return __lst; } }
    }
}
