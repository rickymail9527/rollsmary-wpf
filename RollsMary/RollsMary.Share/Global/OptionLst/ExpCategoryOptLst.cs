using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ExpCategoryOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_ENG = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstAll_ENG = new List<Option>();

        static ExpCategoryOptLst() {

            __lst_ENG.Add(new Option() { Key = "DINE", Title = Lang.txtEat });
            __lst_ENG.Add(new Option() { Key = "STAY", Title = Lang.txtLive });
            __lst_ENG.Add(new Option() { Key = "TRAVEL", Title = Lang.txtWalk });
            __lst_ENG.Add(new Option() { Key = "SHOPPING", Title = Lang.txtShopping });
            __lst_ENG.Add(new Option() { Key = "ENTERTAINMENT", Title = Lang.txtFun });

            __lst = new List<Option>(__lst_ENG);
            __lst.Add(new Option() { Key = "食", Title = Lang.txtEat });
            __lst.Add(new Option() { Key = "住", Title = Lang.txtLive });
            __lst.Add(new Option() { Key = "行", Title = Lang.txtWalk });
            __lst.Add(new Option() { Key = "購", Title = Lang.txtShopping });
            __lst.Add(new Option() { Key = "樂", Title = Lang.txtFun });
            __lst.Add(new Option() { Key = Lang.global_txtAuOther, Title = Lang.global_txtAuOther });


            __lstAll.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);


            __lstAll_ENG.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            __lstAll_ENG.AddRange(__lst_ENG);

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> Options_ENG { get { return __lst_ENG; } }

        public static List<Option> OptionsAll_ENG { get { return __lstAll_ENG; } }
    }
}
