using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerNewsRelatedCategoryOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerNewsRelatedCategoryOptLst() {

            __lst.Add(new Option() { Key = " ", Title = Lang.txtNoPokerNewsRelatedCategory });
            __lst.Add(new Option() { Key = "open_area", Title = Lang.txtPokerGameType_OpenArea });
            __lst.Add(new Option() { Key = "public", Title = Lang.txtPokerGameType_Public });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}
