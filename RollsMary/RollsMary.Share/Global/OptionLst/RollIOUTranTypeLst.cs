using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollIOUTranTypeLst {
        private static List<Option> __lst = new List<Option>();

        static RollIOUTranTypeLst() {
            __lst.Add(new Option() { Key = "IO", Title = Lang.type_IO });
            __lst.Add(new Option() { Key = "IR", Title = Lang.type_IR });
            __lst.Add(new Option() { Key = "SO", Title = Lang.type_SO });
            __lst.Add(new Option() { Key = "CIO", Title = Lang.type_CIO });
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}