using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class SwitchedCommOptLst {
        private static List<Option> __lst = new List<Option>();
        static SwitchedCommOptLst() {
            //__lst.Add(new Option() { Key = "A", Title = Lang.txtAppoint_Stay });
            //__lst.Add(new Option() { Key = "B", Title = Lang.txtAppoint_Traffic });
            //__lst.Add(new Option() { Key = "C", Title = Lang.txtSelfToMacau });
            //__lst.Add(new Option() { Key = "D", Title = Lang.txtInvitePromo });

            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(SysInfo.mLookup.Where(w => w.wType == "MD_SWITCHEDCOMM").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
            }
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
