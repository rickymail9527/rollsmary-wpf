using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialActionTypeLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_DICJ = new List<Option>();

        static FinancialActionTypeLst() {
            __lst.Add(new Option() { Key = "CASH", Title = Lang.typeChipAction_CASH });
            __lst.Add(new Option() { Key = "NNCHIP", Title = Lang.typeChipAction_NNCHIP });            
            __lst.Add(new Option() { Key = "REPAYMENT", Title = Lang.typeChipAction_REPAYMENT });
            __lst.Add(new Option() { Key = "CHIPB", Title = Lang.typeChipAction_CHIPB });

            __lst_DICJ.AddRange(__lst);

            __lst.Add(new Option() { Key = "MTHINTEREST", Title = Lang.typeChipAction_MTHINTEREST });
            __lst.Add(new Option() { Key = "CAPITAL", Title = Lang.typeChipAction_CAPITAL });
            __lst.Add(new Option() { Key = "FREEZE", Title = Lang.typeChipAction_FREEZE });          
        }

        public static List<Option> Options {
            get {
                foreach (var item in __lst) {
                    item.IsEnabled = true;
                }
                return __lst;
            }
        }
        public static List<Option> Options_DICJ {
            get {
                foreach (var item in __lst_DICJ) {
                    item.IsEnabled = true;
                }
                return __lst_DICJ;
            }
        }

    }
}