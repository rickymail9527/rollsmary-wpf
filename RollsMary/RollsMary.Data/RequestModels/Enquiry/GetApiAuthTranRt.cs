using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {
    [DataContract]
    public class GetApiAuthTranRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }
    }
}
