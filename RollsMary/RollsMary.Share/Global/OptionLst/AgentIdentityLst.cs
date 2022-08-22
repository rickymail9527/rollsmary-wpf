using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentIdentityLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentIdentityLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                var _type = "AG_ID_" + LoginInfo.wDept;

                __lst = Func.Get_ValueSourceLineGrp(_type.Length > 15 ? _type.Substring(0, 15) : _type, false);
            }

            if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                var _type = "AG_ID_" + LoginInfo.wDept;

                __lstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
                __lstAll = Func.Get_ValueSourceLineGrp(_type.Length > 15 ? _type.Substring(0, 15) : _type, true);
            }
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}