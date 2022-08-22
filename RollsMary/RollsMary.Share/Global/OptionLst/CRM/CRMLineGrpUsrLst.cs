using System.Collections.Generic;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMLineGrpUsrLst {
        private static List<Option> __lst = new List<Option>();

        static CRMLineGrpUsrLst() {
            if (SysInfo.LineGrpUsr.Count > 0) {
               __lst = SysInfo.LineGrpUsr;
            }
        }

        public static List<Option> Options { get { return __lst; } }
    }



}
