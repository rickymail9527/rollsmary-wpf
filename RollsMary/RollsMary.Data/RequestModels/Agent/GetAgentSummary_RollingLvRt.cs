using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_RollingLvRt : BaseRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentEName { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pDisplayAgentCode { get; set; }


        [DataMember]
        public string pUserLineGrp { get; set; }
    }
}