using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BlackListTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static BlackListTypeOptLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtFalse });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtTrue });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }


    }
}