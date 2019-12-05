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
            __lst.Add(new Option() { Key = "AGENTEXPIRED", Title = Lang.txtAgentExpired, IsEnabled = false });
            __lst.Add(new Option() { Key = "AGENTEXPIREDCREOVER", Title = Lang.txtAgentExpiredCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "UPLVLEXPIRED", Title = Lang.txtUpLvlExpired, IsEnabled = false });
            __lst.Add(new Option() { Key = "UPLVLCREOVER", Title = Lang.txtUpLvlCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "UPLVLEXPIREDCREOVER", Title = Lang.txtUpLvlExpiredCreOver, IsEnabled = false });
            __lst.Add(new Option() { Key = "OWNERCONTACTFAIL", Title = Lang.txtOwnerContactFail, IsEnabled = false });
            __lst.Add(new Option() { Key = "UPLVLCONTACTFAIL", Title = Lang.txtUpLvlContactFail, IsEnabled = false });
            __lst.Add(new Option() { Key = "NOTFULFILLREQ", Title = Lang.txtNotFulfillReq, IsEnabled = false });
            __lst.Add(new Option() { Key = "OTHER", Title = Lang.txtOther, IsEnabled = true });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}