using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    /// <summary>
    /// 道具碼管理->遊戲類
    /// </summary>
    public class EPlayTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_TB = new List<Option>();

        static EPlayTypeLst() {
            __lst.Add(new Option() { Key = "TB", Title = Lang.global_txtTelB }); //TB 電投
            __lst.Add(new Option() { Key = "EB", Title = Lang.txtTelbV2 });   //EB 好E投

            __lst_TB.Add(new Option() { Key = "TB", Title = Lang.global_txtTelB }); //TB 電投

            __lst_TB.Add(new Option() { Key = "EB", Title = Lang.txtTelbV2 });   //EB 好E投
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_TB { get { return __lst_TB; } }
    }
}
