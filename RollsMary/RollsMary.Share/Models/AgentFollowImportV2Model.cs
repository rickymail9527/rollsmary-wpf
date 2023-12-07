using System.ComponentModel;

namespace RollsMary.Share.Models {
    public class AgentFollowImportV2Model : ModelBase {
        [Description("戶口編號")]
        public string wAgentCodeIn { get; set; }
        [Description("戶口號碼")]
        public string wAgentCode { get; set; }
        [Description("中文名稱")]
        public string wAgentName { get; set; }
        [Description("最新跟進組別")]
        public string wTeamName_New { get; set; }
        [Description("最新跟進同事員工號碼")]
        public string wUsrId_New { get; set; }
        [Description("最新跟進同事")]
        public string wUsrCName_New { get; set; }
        [Description("業績跟進組別")]
        public string wTeamName_Comm { get; set; }
        [Description("業績跟進同事員工號碼")]
        public string wUsrId_Comm { get; set; }
        [Description("業績跟進同事")]
        public string wUsrCName_Comm { get; set; }

    }
}
