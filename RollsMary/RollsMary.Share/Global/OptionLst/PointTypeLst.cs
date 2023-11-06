using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class PointTypeLst {
        private static List<Option> __lst = new List<Option>();
        /*
         通用分 = NORMAL
        永利通用分 = WYNN_POINT
        永利不通用分 = WYNN_NONSHARE_POINT
        月息積分 = MTHINT_POINT
        電投積分 = TELEBET_POINT
        行程積分 = TRIP_POINT
        額外積分 = MTB_POINT
 
        */

        static PointTypeLst() {
            __lst.Add(new Option() { Key = "NORMAL", Title = Lang.global_txtNormal });
            __lst.Add(new Option() { Key = "MTHINT_POINT", Title = Lang.wMthInterest });
            __lst.Add(new Option() { Key = "TELEBET_POINT", Title = Lang.global_txtTelB });
            __lst.Add(new Option() { Key = "MTB_POINT", Title = Lang.txtPointTypeMTB });
            //OP#25788 積分累數記錄 修改 加 永利通用分 & 永利不通用分
            __lst.Add(new Option() { Key = "WYNN_POINT", Title = Lang.txtWynnPoint });
            __lst.Add(new Option() { Key = "WYNN_NONSHARE_POINT", Title = Lang.txtWynnNoSharePoint });
            //OP#42165 [新會籍] 行程積分  加 行程積分
            __lst.Add(new Option() { Key = "TRIP_POINT", Title = Lang.txtTripPoint });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}
