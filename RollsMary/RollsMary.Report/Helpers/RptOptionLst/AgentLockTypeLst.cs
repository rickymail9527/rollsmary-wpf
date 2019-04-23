using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AgentLockTypeLst : RollsMary.Base.Helpers.OptionLstBase {
        public AgentLockTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                if (Share.Global.SysInfo.mLookup.Count > 0 ) {
                    Options = Func.Get_ValueSource("AgentLockType", false);
                }
            }
        }
    }
}
