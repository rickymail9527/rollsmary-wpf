using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetCiscoActionHistory_EnquiryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pTelExt_In { get; set; }

        [DataMember]
        public string pIsSuccess { get; set; }
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pTelNo { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }
        [DataMember]
        public DateTime? pDateTo { get; set; }

        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        //[DataMember]
        //public int pCompNo { get; set; }

    }
}