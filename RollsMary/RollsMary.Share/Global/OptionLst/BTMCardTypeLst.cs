using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMCardTypeLst {
        private static List<Option> __lst = new List<Option>();

        static BTMCardTypeLst() {
            __lst.Add(new Option() { Key = "3", Title = Lang.txtBTM_MainCard });
            __lst.Add(new Option() { Key = "6", Title = Lang.txtBTM_SubCard });            
        }

        public static List<Option> Options { get { return __lst; } }
    }
}