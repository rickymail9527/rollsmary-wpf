using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerLeaveActionTypeOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerLeaveActionTypeOptLst() {
            __lst.Add(new Option() { Key = "BTIP", Title = "水錢" });
            __lst.Add(new Option() { Key = "D", Title = "存" });
            __lst.Add(new Option() { Key = "K", Title = "取現" });
            __lst.Add(new Option() { Key = "R", Title = "贖" });
            __lst.Add(new Option() { Key = "S", Title = "轉" });
            __lst.Add(new Option() { Key = "T", Title = "袋" });
            __lst.Add(new Option() { Key = "TIP", Title = "小費" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
