using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RoveStoreTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RoveStoreTypeOptLst() {
            __lst.Add(new Option() { Key = "TRANSFER", Title = Lang.txtTransfer });
            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}

