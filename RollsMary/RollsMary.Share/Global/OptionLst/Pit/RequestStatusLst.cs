using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Pit {

    public class RequestStatusLst {
        private static List<Option> _lst = new List<Option>();
        /*
        RecStatus
	    W - 輪候中
        I - 處理中
        C - 已完成
        P - 部份完成
        T - 已取消
        R - 已拒絕
	    */

        static RequestStatusLst() {
            _lst.Add(new Option() { Key = "W", Title = Lang.typeStatusRequest_Waiting });
            _lst.Add(new Option() { Key = "I", Title = Lang.typeStatusRequest_InProcess });
            _lst.Add(new Option() { Key = "C", Title = Lang.typeStatusRequest_Complete });
            _lst.Add(new Option() { Key = "P", Title = Lang.typeStatusRequest_PartiallyComplete });
            _lst.Add(new Option() { Key = "T", Title = Lang.typeStatusRequest_Cancel });
            _lst.Add(new Option() { Key = "R", Title = Lang.typeStatusRequest_Reject });
        }

        public static List<Option> Options { get { return _lst; } }
       
    }
}