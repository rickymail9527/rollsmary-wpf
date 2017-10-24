using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class ReferralFollowOptLst {
        private static List<Option> __lst = new List<Option>();

        static ReferralFollowOptLst() {
            //__lst.Add(new Option() { Key = "A", Title = Lang.txtTelNotice });
            //__lst.Add(new Option() { Key = "B", Title = Lang.txtNotAnswerCall });
            //__lst.Add(new Option() { Key = "C", Title = Lang.txtFaceConfess });


            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(SysInfo.mLookup.Where(w => w.wType == "REFERRALFOLLOW").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
            }
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
