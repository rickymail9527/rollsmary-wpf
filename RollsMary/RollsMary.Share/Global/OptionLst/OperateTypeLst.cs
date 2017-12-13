using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OperateTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();

        static OperateTypeLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.global_txtEmptyString });
            __lst.Add(new Option() { Key = "OP", Title = Lang.global_txtOperate });
            __lst.Add(new Option() { Key = "EXOP", Title = Lang.global_txtOperateExternal });


            __lstV2.Add(new Option() { Key = "ALLOP", Title = Lang.global_txtOperateAll });
            __lstV2.Add(new Option() { Key = "OP", Title = Lang.global_txtOperate });
            __lstV2.Add(new Option() { Key = "EXOP", Title = Lang.global_txtOperateExternal });

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsV2 { get { return __lst; } }
    }
}