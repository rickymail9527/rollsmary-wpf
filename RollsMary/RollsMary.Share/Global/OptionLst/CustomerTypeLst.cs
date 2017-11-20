using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustomerTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CustomerTypeLst() {
            __lst.Add(new Option() { Key = "IOU", Title = Lang.txtGrpMarker });
            __lst.Add(new Option() { Key = "CHIP", Title = Lang.txtGrpChip });
            __lst.Add(new Option() { Key = "CUST", Title = Lang.txtGrpWinLoss });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}