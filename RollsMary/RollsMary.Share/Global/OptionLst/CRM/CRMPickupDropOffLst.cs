using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class CRMPickupDropOffLst {
        public static List<Option> __lst = new List<Option>();
        static CRMPickupDropOffLst() {
            __lst.Add(new Option() { Key = " ", Title = string.Empty });
            __lst.Add(new Option() { Key = "PU", Title = "PU" + " - " + Lang.txtPickUpTitle });
            __lst.Add(new Option() { Key = "DO", Title = "DO" + " - " + Lang.txtDropOfTitle });
            __lst.Add(new Option() { Key = "EC", Title = "EC" + " - " + Lang.txtExpeditedClearance });
        }
        public static List<Option> Options { get { return __lst; } }
    }
}
