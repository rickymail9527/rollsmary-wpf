using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    public class GetMDAgentCredit_AgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
