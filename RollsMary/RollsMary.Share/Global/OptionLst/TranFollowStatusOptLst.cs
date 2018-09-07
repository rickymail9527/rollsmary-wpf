using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TranFollowStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TranFollowStatusOptLst() {
            __lst.Add(new Option() { Key = "OS", Title = "待接單" });
            __lst.Add(new Option() { Key = "UN_ASSIGN", Title = "未分派" });
            __lst.Add(new Option() { Key = "ASSIGNING", Title = "分派中" });
            __lst.Add(new Option() { Key = "ACCEPT", Title = "已接單" });
            __lst.Add(new Option() { Key = "REJECT", Title = "拒絕" });
            __lst.Add(new Option() { Key = "ALL_REJECT", Title = "全員拒絕" });
            __lst.Add(new Option() { Key = "CANCEL", Title = "取消" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
