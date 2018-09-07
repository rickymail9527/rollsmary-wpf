using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class TeamRoleLst : OptionLstBase {
        public TeamRoleLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "MANAGEMENT", Title = Lang.txtRole_Management_Team });
                Options.Add(new Option() { Key = "SR_MANAGER2", Title = Lang.txtRole_SR_Manager2_Team });
                Options.Add(new Option() { Key = "SR_MANAGER1", Title = Lang.txtRole_SR_Manager1_Team });
                Options.Add(new Option() { Key = "MANAGER", Title = Lang.txtRole_Manager_Team });
                Options.Add(new Option() { Key = "LEADER", Title = Lang.txtRole_Leader_Team });
                Options.Add(new Option() { Key = "MEMBER", Title = Lang.txtRole_Member_Team });


            }
        }

    }

}
