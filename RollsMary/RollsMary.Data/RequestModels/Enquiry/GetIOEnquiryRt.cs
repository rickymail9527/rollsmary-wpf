using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetIOEnquiryRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFDate { get; set; }

        [DataMember]
        public DateTime? pTDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}