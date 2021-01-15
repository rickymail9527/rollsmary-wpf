using System;

namespace RollsMary.Share.Models {
    public class AgentFollowImportModel : ModelBase {
        public String wAgentCodeIn { get; set; }
        public String wAgentCode { get; set; }
        public String wAgentName { get; set; }
        public String wTeamName_Org { get; set; }
        public String wUsrId_Org { get; set; }
        public String wUsrCName_Org { get; set; }
        public String wTeamName_New { get; set; }
        public String wUsrId_New { get; set; }
        public String wUsrCName_New { get; set; }
        public char wIsMainInCharge_New { get; set; }
        public char wIsCommOrg { get; set; }
        public char wIsCommNew { get; set; }
    }
}