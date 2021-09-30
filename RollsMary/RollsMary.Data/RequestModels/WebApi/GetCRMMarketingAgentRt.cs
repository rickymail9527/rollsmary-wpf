using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMMarketingAgentRt : BaseListRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pMatchTarget { get; set; }

        [DataMember]
        public decimal? pMoreThan { get; set; }

        [DataMember]
        public decimal? pLessThan { get; set; }

        [DataMember]
        public string pCondition { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char? pShowSubLevel { get; set; }
    }
}