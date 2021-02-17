using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditTranURemarkLst {
        private static List<Option> __lst = new List<Option>();

        static CreditTranURemarkLst() {
            __lst.Add(new Option() { Key = "PAUSE", Title = Lang.wURemarkOptPause });
            __lst.Add(new Option() { Key = "CIOU", Title = Lang.wURemarkOptCIOU });
            __lst.Add(new Option() { Key = "PAUSE,CIOU", Title = Lang.wURemarkOptPause + ", " + Lang.wURemarkOptCIOU });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}