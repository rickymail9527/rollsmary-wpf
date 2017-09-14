using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ExpCategoryOptLst {
        private static List<Option> __lst = new List<Option>();

        static ExpCategoryOptLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            __lst.Add(new Option() { Key = Lang.txtEat, Title = Lang.txtEat });
            __lst.Add(new Option() { Key = Lang.txtLive, Title = Lang.txtLive });
            __lst.Add(new Option() { Key = Lang.txtWalk, Title = Lang.txtWalk });
            __lst.Add(new Option() { Key = Lang.txtShopping, Title = Lang.txtShopping });
            __lst.Add(new Option() { Key = Lang.txtFun, Title = Lang.txtFun });
            __lst.Add(new Option() { Key = Lang.global_txtAuOther, Title = Lang.global_txtAuOther });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
