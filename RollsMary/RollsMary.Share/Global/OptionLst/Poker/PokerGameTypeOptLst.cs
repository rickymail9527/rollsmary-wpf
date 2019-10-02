using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerGameTypeOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerGameTypeOptLst() {

            __lst.Add(new Option() { Key = "open_area", Title = Lang.txtPokerGameType_OpenArea });
            __lst.Add(new Option() { Key = "public", Title = Lang.txtPokerGameType_Public });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}
