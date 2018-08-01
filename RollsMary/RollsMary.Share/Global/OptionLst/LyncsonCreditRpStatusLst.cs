using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LyncsonCreditRpStatusLst {
        private static List<Option> __lst;

        static LyncsonCreditRpStatusLst() {
            __lst = null;
            __lst = new List<Option>();
            
            __lst.Add(new Option() { Key = "P", Title = Lang.global_txtInProgress });
            __lst.Add(new Option() { Key = "C", Title = Lang.Action_Complete });
            __lst.Add(new Option() { Key = "U", Title = Lang.txtUnHandle });
        }

        public static List<Option> Options {
            get {                
                return __lst;
            }
        }
    }
}