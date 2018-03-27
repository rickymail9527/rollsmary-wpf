using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMConsumptionOptLst {
        private static List<Option> __lst = new List<Option>();

        static BTMConsumptionOptLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtBTM_NotAllowExpense });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtBTM_ShareCredit });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtBTM_NonShareCredit });            
        }

        public static List<Option> Options { get { return __lst; } }
    }
}