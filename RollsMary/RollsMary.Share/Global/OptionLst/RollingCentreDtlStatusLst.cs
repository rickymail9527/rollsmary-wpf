
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollingCentreDtlStatusLst {
        private static List<Option> __lst = new List<Option>();

        static RollingCentreDtlStatusLst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.txtShowUsed });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtNotUsed });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtHasReturn });
            __lst.Add(new Option() { Key = "V", Title = Lang.global_btnCancel });
            
            //IOU 已回M..但資金未還原
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtIOU_HasSettleNoReturn });
            
            //IOU 資金已還原但未回M
            __lst.Add(new Option() { Key = "Z", Title = Lang.txtIOU_NoSettleHasReturn });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}