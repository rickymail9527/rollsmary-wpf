using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RollingCentreTranTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollingCentreTranTypeOptLst() {

            __lst.Add(new Option() { Key = "CR", Title = Lang.typeChipTran_CR });
            __lst.Add(new Option() { Key = "CS", Title = Lang.typeChipTran_CS });
            __lst.Add(new Option() { Key = "IO", Title = Lang.type_IO });
            __lst.Add(new Option() { Key = "IR", Title = Lang.type_IR });
            __lst.Add(new Option() { Key = "SO", Title = Lang.type_SO });
            __lst.Add(new Option() { Key = "SR", Title = Lang.type_SR });
            __lst.Add(new Option() { Key = "CIO", Title = Lang.type_CIO });
            __lst.Add(new Option() { Key = "CIR", Title = Lang.type_CIR });
            __lst.Add(new Option() { Key = "PO", Title = Lang.type_PO });
            __lst.Add(new Option() { Key = "PR", Title = Lang.type_PR });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}

