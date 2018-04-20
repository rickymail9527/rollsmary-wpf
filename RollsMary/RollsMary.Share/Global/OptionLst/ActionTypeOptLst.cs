using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ActionTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static ActionTypeOptLst() {
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "ADJ", Title = Lang.global_btnReturn });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
