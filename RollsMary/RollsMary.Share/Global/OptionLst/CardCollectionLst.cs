using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CardCollectionLst {
        private static List<Option> __lst = new List<Option>();

        static CardCollectionLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtCardCollection1 });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtCardCollection2 });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}