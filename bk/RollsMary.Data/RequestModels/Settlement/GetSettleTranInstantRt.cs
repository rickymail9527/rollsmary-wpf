using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranInstantRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pPaidCompNo { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSettleType { get; set; }

        [DataMember]
        public string pEliteMember { get; set; }
    }
}