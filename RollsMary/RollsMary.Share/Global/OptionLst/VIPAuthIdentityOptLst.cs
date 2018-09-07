


using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class VIPAuthIdentityOptLst {


        private static List<Option> __lst = new List<Option>();




        static VIPAuthIdentityOptLst() {
            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(
                    SysInfo.mLookup.Where(w => w.wType == "ACCT_AUTHTYPE").OrderBy(x => x.wSeqNo)
                    .Select(s => new Option() { Key = s.wCode, Title = s.wCode == "BOSS" ? Lang.txtMDBossTips : s.wTitle }).ToList()

                    );
            }



        }


        public static List<Option> Options { get { return __lst; } }






    }
}