using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentCreditLabelLst {
        private static List<Option> __lst = new List<Option>();
        public AgentCreditLabelLst() {
            __lst = new List<Option>();
            foreach (mLookupModel model in Share.Global.SysInfo.mLookup.Where(v => v.wType.Equals("AGENTCREDITLBL")).OrderBy(v => v.wSeqNo))
                __lst.Add(new Option { Key = model.wCode, Title = model.wTitle });
        }
        public static List<Option> Options {
            get {
                if(__lst.Count.Equals(0))
                    foreach (mLookupModel model in Share.Global.SysInfo.mLookup.Where(v => v.wType.Equals("AGENTCREDITLBL")).OrderBy(v => v.wSeqNo))
                        __lst.Add(new Option { Key = model.wCode, Title = model.wTitle });
                return __lst;
            }
        }

    }
}