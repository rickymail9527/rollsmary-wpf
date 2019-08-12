using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbCreditTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelbCreditTypeOptLst() {
			__lst.Add(new Option() { Key = "CREDIT", Title = Lang.txtCashType_Credit });
			__lst.Add(new Option() { Key = "CHIPB", Title = Lang.txtChipTranTypeB });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}