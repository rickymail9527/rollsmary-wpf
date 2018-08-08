using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    /// <summary>
    /// OP#7072 出M不成功
    /// </summary>
    public class IOURejectReasonOptLst {
        private static List<Option> __lst = new List<Option>();

        static IOURejectReasonOptLst() {
            __lst.Add(new Option() { Key = "AgentExpired", Title = Lang.txtAgentExpired, IsEnabled = false });
            __lst.Add(new Option() { Key = "AgentExpiredCreOver", Title = Lang.txtAgentExpiredCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "UpLvlExpired", Title = Lang.txtUpLvlExpired, IsEnabled = false });
            __lst.Add(new Option() { Key = "UpLvlCreOver", Title = Lang.txtUpLvlCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "UpLvlExpiredCreOver", Title = Lang.txtUpLvlExpiredCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "OwnerContactFail", Title = Lang.txtOwnerContactFail, IsEnabled = false });
            __lst.Add(new Option() { Key = "UpLvlContactFail", Title = Lang.txtUpLvlContactFail, IsEnabled = false });
            __lst.Add(new Option() { Key = "NotFulfillReq", Title = Lang.txtNotFulfillReq, IsEnabled = false });
            __lst.Add(new Option() { Key = "Other", Title = Lang.txtOther, IsEnabled = true });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}