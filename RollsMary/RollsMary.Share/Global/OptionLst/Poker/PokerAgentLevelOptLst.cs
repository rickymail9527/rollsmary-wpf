using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerAgentLevelOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerAgentLevelOptLst() {

            __lst.Add(new Option() { Key = "1", Title = "1" });
            __lst.Add(new Option() { Key = "2", Title = "2" });
            __lst.Add(new Option() { Key = "3", Title = "3" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
