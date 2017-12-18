using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentSummary_CustomerByAgentCodeRt : BaseListRt {
        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pIncludeTerminate { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}
