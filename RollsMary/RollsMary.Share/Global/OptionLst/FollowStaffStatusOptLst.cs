using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class FollowStaffStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static FollowStaffStatusOptLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.FollowStaffStatus_I });
            __lst.Add(new Option() { Key = "S_CF", Title = Lang.FollowStaffStatus_S_CF });
            __lst.Add(new Option() { Key = "S_ON", Title = Lang.FollowStaffStatus_S_ON });
            __lst.Add(new Option() { Key = "C_OFF", Title = Lang.FollowStaffStatus_C_OFF });
            __lst.Add(new Option() { Key = "R", Title = Lang.FollowStaffStatus_R });
            __lst.Add(new Option() { Key = "X", Title = Lang.FollowStaffStatus_X });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
