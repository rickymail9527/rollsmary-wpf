using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SexOptLst {
        private static List<Option> __lst = new List<Option>();

        static SexOptLst() {
            __lst.Add(new Option() { Key = "M", Title = Lang.txtSexOptM });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtSexOptF });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}