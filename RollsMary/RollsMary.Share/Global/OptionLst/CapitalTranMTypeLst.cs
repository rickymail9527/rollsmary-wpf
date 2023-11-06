using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CapitalTranMTypeLst {
        private static List<Option> __lst = new List<Option>();
        //Property 名: wMType value {IOU, CH, IOUY, IOUF} => {一般, 個人, 營運, 海外}
        static CapitalTranMTypeLst() {
            __lst.Add(new Option() { Key = "IOU", Title = Lang.global_txtMTypeIOU });
            __lst.Add(new Option() { Key = "CH", Title = Lang.txtPersonal });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtForeign });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtOperate });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}
