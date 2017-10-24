using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignCapitalTypeV2Lst {
        private static List<Option> __lst = new List<Option>();

        static ForeignCapitalTypeV2Lst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.typeBPlayCapital_CASH });
            __lst.Add(new Option() { Key = "CM", Title = Lang.typeBPlayCapital_MCASH });
            __lst.Add(new Option() { Key = "I", Title = Lang.typeBPlayCapital_IOU });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}