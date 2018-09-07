using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class FollowStaffStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static FollowStaffStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = "未確認" });
            __lst.Add(new Option() { Key = "A", Title = "已上班" });
            __lst.Add(new Option() { Key = "F", Title = "拒絕" });
            __lst.Add(new Option() { Key = "S", Title = "取消" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
