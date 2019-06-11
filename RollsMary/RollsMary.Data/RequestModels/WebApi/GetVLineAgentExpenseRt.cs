using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineAgentExpenseRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pAgentName { get; set; }
        [DataMember]
        public DateTime? pFromDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pYearMonth { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pExpTypeCode { get; set; }
    }
}