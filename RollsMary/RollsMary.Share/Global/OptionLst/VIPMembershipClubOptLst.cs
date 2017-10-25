using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class VIPMembershipClubOptLst {
        private static List<Option> __lst = new List<Option>();
        static VIPMembershipClubOptLst() {
            __lst = new List<Option>();
            foreach (mLookupModel model in Share.Global.SysInfo.mLookup.Where(v => v.wType.Equals("MEMBERSHIP_CLUB")).OrderBy(v => v.wSeqNo))
                __lst.Add(new Option { Key = model.wCode, Title = model.wTitle, KeyID = model.wSeqNo });
        }
        public static List<Option> Options { get { return __lst; } }
    }
}
