using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class MeetUpReasonOptLst {
        private static List<Option> __lst = new List<Option>();
        static MeetUpReasonOptLst() {
            //__lst.Add(new Option() { Key = "A", Title = Lang.txtAppoint_Stay });
            //__lst.Add(new Option() { Key = "B", Title = Lang.txtAppoint_Traffic });
            //__lst.Add(new Option() { Key = "C", Title = Lang.txtSelfToMacau });
            //__lst.Add(new Option() { Key = "D", Title = Lang.txtInvitePromo });

            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(SysInfo.mLookup.Where(w => w.wType == "MEETUPREASON").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
            }
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
