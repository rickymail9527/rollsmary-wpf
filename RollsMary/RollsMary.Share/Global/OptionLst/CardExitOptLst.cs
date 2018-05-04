
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CardExitOptLst {
        private static List<Option> __lst = new List<Option>();

        static CardExitOptLst() {
            __lst.Add(new Option() { Key = "P", Title = Lang.wNotExit });
            __lst.Add(new Option() { Key = "C", Title = Lang.typeStatusBPlay_Exit });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}