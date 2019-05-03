using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class wStatusLst {
        private static List<Option> __lst;

        static wStatusLst() {
            __lst = null;
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "O", Title = Lang.global_txtCreditTranStatusO });
            __lst.Add(new Option() { Key = "C", Title = Lang.global_txtCreditTranStatusC });
        }

        public static List<Option> Options {
            get {                
                return __lst;
            }
        }
    }
}