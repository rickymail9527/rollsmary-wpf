using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ShowSettleOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ShowSettleOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtMRemainderRecord });
            __lst.Add(new Option() { Key = "R", Title = Lang.txtMReturnRecord });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtPreMOfTM });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}