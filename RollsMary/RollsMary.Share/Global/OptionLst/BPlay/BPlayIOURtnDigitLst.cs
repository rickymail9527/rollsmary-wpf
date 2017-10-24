using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayIOURtnDigitLst {
        private static List<Option> __lst = new List<Option>();

        static BPlayIOURtnDigitLst() {
            __lst.Add(new Option() { Key = "-2", Title = Lang.typeDigitH });
            __lst.Add(new Option() { Key = "-3", Title = Lang.typeDigitK });
            __lst.Add(new Option() { Key = "-4", Title = Lang.typeDigit10K });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}