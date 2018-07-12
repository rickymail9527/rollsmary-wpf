using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranDtlSumRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pSettleTranNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pTryRun { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}