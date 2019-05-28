using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollRefNoTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollRefNoTypeOptLst() {
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "OPERATE", Title = Lang.txtOperateRefNo });
            __lst.Add(new Option() { Key = "BPLAY", Title = Lang.global_txtBPlayRefNo2 });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}