
using System;

namespace RollsMary.Share.Models {

    public class AgentIdentifyUpdateModel {
        public String wAgentCodeIn { get; set; }
        public String wAgentCode_Old { get; set; }
        public String wCName { get; set; }
        public String wAgentType_Org { get; set; }
        public String wAgentType_New { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public String wBatchNo { get; set; }


    }
}