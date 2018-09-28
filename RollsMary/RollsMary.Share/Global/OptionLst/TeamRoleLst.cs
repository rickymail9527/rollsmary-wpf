using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TeamRoleLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_KPI = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstAll_KPI = new List<Option>();

        static TeamRoleLst() {
            __lst.Add(new Option() { Key = "MANAGEMENT", Title = Lang.txtRole_Management_Team });
            __lst.Add(new Option() { Key = "SR_MANAGER2", Title = Lang.txtRole_SR_Manager2_Team });
            __lst.Add(new Option() { Key = "SR_MANAGER1", Title = Lang.txtRole_SR_Manager1_Team });
            __lst.Add(new Option() { Key = "MANAGER", Title = Lang.txtRole_Manager_Team });
            __lst.Add(new Option() { Key = "LEADER", Title = Lang.txtRole_Leader_Team });
            __lst.Add(new Option() { Key = "MEMBER", Title = Lang.txtRole_Member_Team });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

            __lst_KPI.Add(new Option() { Key = "MANAGER", Title = Lang.txtRole_Manager_Team });
            __lst_KPI.Add(new Option() { Key = "LEADER", Title = Lang.txtRole_Leader_Team });
            __lst_KPI.Add(new Option() { Key = "MEMBER", Title = Lang.txtRole_Member_Team });

            __lstAll_KPI.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll_KPI.AddRange(__lst_KPI);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_KPI { get { return __lst_KPI; } }

        public static List<Option> OptionsAll_KPI { get { return __lstAll_KPI; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> RoleTargetOptions { get { return __lst.FindAll(s => s.Key != "MANAGEMENT" && s.Key != "MEMBER"); } }

        public static List<Option> RoleTargetOptionsAll { get { return __lstAll.FindAll(s => s.Key != "MANAGEMENT" && s.Key != "MEMBER"); } }
    }
}