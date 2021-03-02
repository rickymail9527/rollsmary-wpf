using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetSettleCommisionEnquiryRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public int pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}