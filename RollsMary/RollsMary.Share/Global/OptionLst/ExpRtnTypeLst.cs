using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ExpRtnTypeLst {
        private static List<Option> __lst = new List<Option>();

        static ExpRtnTypeLst() {
            __lst.Add(new Option() { Key = "RTN", Title = "" });
            __lst.Add(new Option() { Key = "COMM", Title = Lang.txtCommission });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}