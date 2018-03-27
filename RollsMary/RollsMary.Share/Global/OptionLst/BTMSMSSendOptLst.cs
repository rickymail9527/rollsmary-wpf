using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMSMSSendOptLst {
        private static List<Option> __lst = new List<Option>();

        static BTMSMSSendOptLst() {
            __lst.Add(new Option() { Key = "0", Title = Lang.global_txtNo });
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtYes});            
        }

        public static List<Option> Options { get { return __lst; } }
    }
}