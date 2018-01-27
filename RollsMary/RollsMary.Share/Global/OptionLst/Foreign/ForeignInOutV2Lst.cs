using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignInOutV2Lst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_Exp = new List<Option>();
        private static List<Option> __lst_ExpCode = new List<Option>();

        static ForeignInOutV2Lst() {
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtForeignCashOut });
            __lst.Add(new Option() { Key = "CASHI", Title = Lang.txtForeignCashIn });
            __lst.Add(new Option() { Key = "TIPS", Title = Lang.wTIPS});
            __lst.Add(new Option() { Key = "REDEN", Title = Lang.txtForeignRedEnvelopes });
            __lst.Add(new Option() { Key = "PCASH", Title = Lang.txtForeignPettyCash });
            __lst.Add(new Option() { Key = "EXPRE", Title = Lang.txtForeignExpRebate });


            __lst_Exp.Add(new Option() { Key = "EXP", Title = Lang.typeEXPENSE_Core});

            __lst_ExpCode = Func.Get_ValueSource("FOREIGN_EXPTYPE", false);
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> Options_Exp {
            get {
                return __lst_Exp;
            }
        }

        public static List<Option> Options_ExpCode {
            get {
                return __lst_ExpCode;
            }
        }
    }
}