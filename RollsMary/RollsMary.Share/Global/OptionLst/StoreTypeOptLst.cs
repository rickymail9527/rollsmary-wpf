using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class StoreTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static StoreTypeOptLst() {
            __lst.Add(new Option() { Key = "L", Title = Lang.txtStoreLocal});
            __lst.Add(new Option() { Key = "O", Title = Lang.txtIsStoreOther});
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}