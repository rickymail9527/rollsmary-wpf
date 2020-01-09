using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.ComponentModel;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    [Description("GetAgentSummary_Exist Request Model (模組)")]
    public class GetAgentSummaryRt : BaseRt {

        [DataMember]
        [Description("Cage Code (場地)")]
        public string pCageCodeIn { get; set; }

        [DataMember]
        [Description("Agent Code (戶口)")]
        public string pAgentCode { get; set; }

        [DataMember]
        [Description("Agent EName (戶口英文名)")]
        public string pAgentEName { get; set; }

        [DataMember]
        [Description("Agent CName (戶口中文名)")]
        public string pAgentCName { get; set; }

        [DataMember]
        [Description("AgentCodeIn (戶口編號)")]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pDisplayAgentCode { get; set; }


        [DataMember]
        public string pUserLineGrp { get; set; }
    }
}