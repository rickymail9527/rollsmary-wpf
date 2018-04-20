using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCustomerUC_AgentRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }
    }
}