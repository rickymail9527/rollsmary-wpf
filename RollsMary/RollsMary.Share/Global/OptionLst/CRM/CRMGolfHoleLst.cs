using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMGolfHoleLst {
        public static List<Option> __lst = new List<Option>();

        static CRMGolfHoleLst() {
            __lst.Add(new Option() { Key = " ", Title = string.Empty });
            __lst.Add(new Option() { Key = "36holes", Title = "36" + Lang.txtGolfHole });
            __lst.Add(new Option() { Key = "27holes", Title = "27" + Lang.txtGolfHole });
            __lst.Add(new Option() { Key = "18holes", Title = "18" + Lang.txtGolfHole });
            __lst.Add(new Option() { Key = "9holes", Title = "9" + Lang.txtGolfHole });
            __lst.Add(new Option() { Key = "50balls", Title = "50" + Lang.txtGolfBall });
            __lst.Add(new Option() { Key = "100balls", Title = "100" + Lang.txtGolfBall });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
