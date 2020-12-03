using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ExpTypeLst {
        private static List<Option> __lst = new List<Option>();

        static ExpTypeLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.txtInternalExp });
            __lst.Add(new Option() { Key = "E", Title = Lang.txtExternalExp });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}