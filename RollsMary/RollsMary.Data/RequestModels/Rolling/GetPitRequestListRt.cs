using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetPitRequestListRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pTicketNumber { get; set; }

        [DataMember]
        public DateTime? pStartDT { get; set; }

        [DataMember]
        public DateTime? pEndDT { get; set; }

        [DataMember]
        public string pRecStatus { get; set; }

        [DataMember]
        public string pReferNo { get; set; }

        [DataMember]
        public string pSourceType { get; set; }
    }
}
