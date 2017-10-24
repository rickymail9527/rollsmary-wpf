using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PlayTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstPlayMethod = new List<Option>();

        static PlayTypeLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.global_txtEmptyString });
            __lst.Add(new Option() { Key = "LIVE", Title = Lang.global_txtLive });
            __lst.Add(new Option() { Key = "LIVE_RM", Title = Lang.global_txtLive + " (" + Lang.global_txtGunnerMachine + ")" });
            __lst.Add(new Option() { Key = "TEL", Title = Lang.global_txtTel });
            __lst.Add(new Option() { Key = "TEL_RM", Title = Lang.global_txtTel + " (" + Lang.global_txtGunnerMachine + ")" });

            __lstPlayMethod.Add(new Option { Key = "", Title = Lang.global_txtSelectAll });
            __lstPlayMethod.Add(new Option { Key = "LIVE", Title = Lang.global_txtLive });
            __lstPlayMethod.Add(new Option { Key = "SCM", Title = Lang.global_txtSCMTelB });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_PlayMethod { get { return __lstPlayMethod; } }
    }
}