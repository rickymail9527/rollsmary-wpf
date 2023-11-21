using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace RollsMary.Share.Global.OptionLst {
    public class AgentRelatedOutstandingIdentityOptLst {
        public static List<Option> __lst = new List<Option>();
        static AgentRelatedOutstandingIdentityOptLst() {
            __lst.Add(new Option() { Key = "OWNER", Title = Lang.AuthIdentityOWNER });
            __lst.Add(new Option() { Key = "BOSS", Title = Lang.txtBoss });
            __lst.Add(new Option() { Key = "MDBOSS", Title = Lang.txtMDBoss });
            __lst.Add(new Option() { Key = "PIT_CUST", Title = Lang.txtPitCust });
            __lst.Add(new Option() { Key = "CHIP_CR", Title = Lang.txtWithdrawer });
            __lst.Add(new Option() { Key = "CHIP_CS", Title = Lang.wDepositor });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.global_txtBorrower });
            __lst.Add(new Option() { Key = "CENTRE", Title = Lang.txtRollBy });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
