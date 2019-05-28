using System.ComponentModel;
using System.Linq;

namespace RollsMary.Share.Models {
    public class KPIRoleCommSetImportModel {
        [Description("小組")]
        public string wTeamName { get; set; }

        public long wTeamRid { get; set; }

        [Description("年份")]
        public string wYear { get; set; }

        [Description("月份")]
        public string wMonth { get; set; }

        [Description("組別ID")]
        public string wGroupIDStr { get; set; }

        public string wGroupID {
            get {
                return Global.OptionLst.MDTeamLst.Options.Where(m => m.Title == wGroupIDStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("身份")]
        public string wRoleStr { get; set; }

        public string wRole {
            get {
                return Global.OptionLst.TeamRoleLst.Options.Where(m => m.Title == wRoleStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("佣金率")]
        public decimal wCommRate { get; set; }
    }
}
