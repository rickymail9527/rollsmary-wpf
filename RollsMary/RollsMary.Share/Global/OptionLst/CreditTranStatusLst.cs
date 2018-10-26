using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditTranStatusLst {
        private static List<Option> __lst = new List<Option>();

        static CreditTranStatusLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.global_txtCreditTranStatusO });
            __lst.Add(new Option() { Key = "C", Title = Lang.global_txtCreditTranStatusC });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}