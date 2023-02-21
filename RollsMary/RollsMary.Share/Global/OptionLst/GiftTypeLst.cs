using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class GiftTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_WO_CASH = new List<Option>();

        static GiftTypeLst() {
            __lst.Add(new Option() { Key = "POINTS", Title = Lang.txtPoint });
            __lst.Add(new Option() { Key = "ITEM", Title = Lang.txtGift });
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash });


            __lst_WO_CASH.Add(new Option() { Key = "POINTS", Title = Lang.txtPoint });
            __lst_WO_CASH.Add(new Option() { Key = "ITEM", Title = Lang.txtGift });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_WO_CASH { get { return __lst_WO_CASH; } }
    }
}