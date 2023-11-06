using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUoSpIouSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}