using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class CRMPickupDropOffLst {
        public static List<Option> __lst = new List<Option>();

        //OP#1141 修改服務類型            
        static CRMPickupDropOffLst()
        {
            __lst.Add(new Option() { Key = " ", Title = string.Empty });
            __lst.Add(new Option() { Key = "PNE", Title = Lang.txtPickUpTitle + "-" +  Lang.txtNormalExpeditedClearance });   //接機-普通快速通關
            __lst.Add(new Option() { Key = "DNE", Title = Lang.txtDropOfTitle + "-" + Lang.txtNormalExpeditedClearance });   //送機-普通快速通關
            __lst.Add(new Option() { Key = "PVE", Title = Lang.txtPickUpTitle + "-" + Lang.txtVIPExpeditedClearance });    //接機-VIP快速通關     
            __lst.Add(new Option() { Key = "DVE", Title = Lang.txtDropOfTitle + "-" + Lang.txtVIPExpeditedClearance });    //送機-VIP快送通關
        }

        #region 原始情況
        //static CRMPickupDropOffLst() {
        //    __lst.Add(new Option() { Key = " ", Title = string.Empty });
        //    __lst.Add(new Option() { Key = "PU", Title = "PU" + " - " + Lang.txtPickUpTitle }); //接機
        //    __lst.Add(new Option() { Key = "DO", Title = "DO" + " - " + Lang.txtDropOfTitle }); //送機
        //    __lst.Add(new Option() { Key = "EC", Title = "EC" + " - " + Lang.txtExpeditedClearance }); //快速通關
        //}
        #endregion
        public static List<Option> Options { get { return __lst; } }
    }
}
