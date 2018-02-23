using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustomerChipTranStoreTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static CustomerChipTranStoreTypeOptLst() {
            __lst.Add(new Option() { Key = "STORE_M", Title = Lang.typeChip_StoreM });
            __lst.Add(new Option() { Key = "STORE_C", Title = Lang.typeChip_StoreC });
            __lst.Add(new Option() { Key = "CHIP", Title = Lang.typeChip_NNChip });
            __lst.Add(new Option() { Key = "WIN", Title = Lang.txtWin });
            __lst.Add(new Option() { Key = "STORE_T", Title = Lang.type_TSO });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}