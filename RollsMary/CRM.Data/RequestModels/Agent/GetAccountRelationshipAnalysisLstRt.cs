using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetAccountRelationshipAnalysisLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pAgentLevel { get; set; }

        [DataMember]
        public string pLvlAgentCodeIn { get; set; }
    }
}
