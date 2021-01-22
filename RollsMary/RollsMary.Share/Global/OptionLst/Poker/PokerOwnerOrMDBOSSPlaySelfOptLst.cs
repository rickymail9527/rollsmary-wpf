using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerOwnerOrMDBOSSPlaySelfOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerOwnerOrMDBOSSPlaySelfOptLst() {

            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtYes });
            __lst.Add(new Option() { Key = "N", Title = Lang.global_txtNo });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
