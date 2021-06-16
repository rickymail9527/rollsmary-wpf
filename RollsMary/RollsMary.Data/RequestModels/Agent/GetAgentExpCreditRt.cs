using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentExpCreditRt : BaseRt {

        [DataMember]
        public string pUpLvlAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
    }
}
