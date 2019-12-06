using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetSettleTranMthForOpenTranRequestRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMthFrom { get; set; }

        [DataMember]
        public string pYearMthTo { get; set; }

        [DataMember]
        public int? pPaidCompNo { get; set; }

        [DataMember]
        public string pPaidCageCodeIn { get; set; }
    }
}
