using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TranFollowStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TranFollowStatusOptLst() {
            __lst.Add(new Option() { Key = "I_MANUAL", Title = Lang.OpTranFollowStatus_I_MANUAL });
            __lst.Add(new Option() { Key = "I_MOVE", Title = Lang.OpTranFollowStatus_I_MOVE });
            __lst.Add(new Option() { Key = "O_NEW", Title = Lang.OpTranFollowStatus_O_NEW });
            __lst.Add(new Option() { Key = "O_END", Title = Lang.OpTranFollowStatus_O_END });
            __lst.Add(new Option() { Key = "I_AUTO", Title = Lang.OpTranFollowStatus_I_AUTO });
            __lst.Add(new Option() { Key = "S", Title = Lang.OpTranFollowStatus_S });
            __lst.Add(new Option() { Key = "R", Title = Lang.OpTranFollowStatus_R });
            __lst.Add(new Option() { Key = "R_ALL", Title = Lang.OpTranFollowStatus_R_ALL });
            __lst.Add(new Option() { Key = "X", Title = Lang.OpTranFollowStatus_X });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
