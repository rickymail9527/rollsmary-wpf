using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetAgentCredit_AgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

       
        [DataMember]
        public string pLineGrp { get; set; }
    }
}