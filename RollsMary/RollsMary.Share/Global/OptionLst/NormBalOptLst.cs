using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class NormBalOptLst {
        private static List<Option> __lst = new List<Option>();
        static NormBalOptLst() {
            __lst.Add(new Option() { Key = "D", Title = Lang.txtAccountingDebit });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtAccountingCredit });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
