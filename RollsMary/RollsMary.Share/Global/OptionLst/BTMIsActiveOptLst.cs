using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMIsActiveOptLst {
        private static List<Option> __lst = new List<Option>();

        static BTMIsActiveOptLst() {
            __lst.Add(new Option() { Key = "0", Title = Lang.txtBTM_TakeCardLater });
            __lst.Add(new Option() { Key = "1", Title = Lang.txtBTM_TakeCardNow });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}