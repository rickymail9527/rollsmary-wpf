using System.Runtime.Serialization;
using System.ComponentModel;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    [Description("GetAgentSummary_Permit Request Model (模組)")]
    public class GetAgentSummary_PermitRt : BaseListRt {

        [DataMember]
        [Description("AgentCodeIn (戶口編號)")]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        [Description("User ID (用戶編號)")]
        public long pUsrRid { get; set; }
    }
}
