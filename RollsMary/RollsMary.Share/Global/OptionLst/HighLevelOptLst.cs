using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class HighLevelOptLst {
        private static List<Option> __lst = new List<Option>();

        static HighLevelOptLst() {
            __lst.Add(new Option() { Key = "BIG", Title = Lang.txtBigAmt });
            __lst.Add(new Option() { Key = "HIGH", Title = Lang.txtHighAmt });
            __lst.Add(new Option() { Key = "GIANT", Title = Lang.txtGiantAmt });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
