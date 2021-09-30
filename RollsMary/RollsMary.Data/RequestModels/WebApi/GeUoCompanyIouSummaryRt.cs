using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GeUoCompanyIouSummaryRt : BaseListRt {

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}