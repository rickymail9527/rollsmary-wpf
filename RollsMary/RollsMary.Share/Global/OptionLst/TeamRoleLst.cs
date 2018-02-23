using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TeamRoleLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static TeamRoleLst() {
            __lst.Add(new Option() { Key = "LEADER", Title = Lang.txtRole_Leader_Team });
            __lst.Add(new Option() { Key = "MEMBER", Title = Lang.txtRole_Member_Team });
            __lst.Add(new Option() { Key = "DIRECTOR", Title = Lang.txtRole_Director_Team });
            __lst.Add(new Option() { Key = "VP", Title = Lang.txtRole_VP_Team });
            __lst.Add(new Option() { Key = "MANAGER", Title = Lang.txtRole_Manager_Team });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}