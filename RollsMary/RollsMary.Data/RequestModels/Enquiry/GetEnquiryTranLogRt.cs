using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetEnquiryTranLogRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pDataCode { get; set; }

        [DataMember]
        public short pOperation { get; set; }

        [DataMember]
        public string pLogDesc { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pUpdBy { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pIsForeignGrp { get; set; }
    }
}