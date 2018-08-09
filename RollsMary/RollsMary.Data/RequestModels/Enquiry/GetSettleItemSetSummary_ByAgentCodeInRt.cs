using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetSettleItemSetSummary_ByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


    }
}