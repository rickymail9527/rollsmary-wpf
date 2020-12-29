using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetIOUPenaltyDailyDtlRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long? pPenaltyRID { get; set; }

        [DataMember]
        public string pMType { get; set; }
    }
}