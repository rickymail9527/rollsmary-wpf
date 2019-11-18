using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditTranPresetStatusLst {
        private static List<Option> __lst = new List<Option>();

        static CreditTranPresetStatusLst() {
            __lst.Add(new Option() { Key = "P", Title = Lang.txtStatusPending });
            __lst.Add(new Option() { Key = "A", Title = Lang.txtStatusActive });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtStatusCancel });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtStatusDone });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}