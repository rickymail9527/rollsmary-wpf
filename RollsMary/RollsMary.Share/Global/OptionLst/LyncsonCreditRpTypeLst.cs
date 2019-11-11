using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LyncsonCreditRpTypeLst {
        private static List<Option> __lst;

        static LyncsonCreditRpTypeLst() {
            __lst = null;
            __lst = new List<Option>();

            __lst.Add(new Option() { Key = "CORP", Title = Lang.txtCompany });
            __lst.Add(new Option() { Key = "PERSONAL", Title = Lang.txtPersonal });
        }

        public static List<Option> Options {
            get {                
                return __lst;
            }
        }
    }
}