using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class wStatusLst {
        private static List<Option> __lst;
        private static List<Option> __lst_IsVoid;

        static wStatusLst() {
            __lst = null;
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "O", Title = Lang.global_txtCreditTranStatusO });
            __lst.Add(new Option() { Key = "C", Title = Lang.global_txtCreditTranStatusC });

            __lst_IsVoid = new List<Option>();
            __lst_IsVoid.Add(new Option() { Key = "N", Title = Lang.global_txtCreditTranStatusO });
            __lst_IsVoid.Add(new Option() { Key = "Y", Title = Lang.global_txtCreditTranStatusC });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> Options_IsVoid {
            get {
                return __lst_IsVoid;
            }
        }
    }
}