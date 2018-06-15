using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class GetTelbCustSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCustId { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public DateTime? pLastUpdateFm { get; set; }

        [DataMember]
        public DateTime? pLastUpdateTo { get; set; }

        [DataMember]
        public long pUpLvlCustomerRid { get; set; }

        [DataMember]
        public string pPlatform { get; set; }
    }
}
