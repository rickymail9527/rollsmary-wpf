using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class PropsChipTranTypeLst {
        private static List<Option> __lst = new List<Option>();

        static PropsChipTranTypeLst() {
            __lst.Add(new Option() { Key = "CS", Title = Lang.typeChipTran_CS });
            __lst.Add(new Option() { Key = "CR", Title = Lang.typeChipTran_CR });

        }
        public static List<Option> Options { get { return __lst; } }
    }
}
