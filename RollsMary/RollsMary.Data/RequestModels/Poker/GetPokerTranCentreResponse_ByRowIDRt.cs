using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranCentreResponse_ByRowIDRt : BaseListRt {
        [DataMember]
        public long pPokerTranCentreRID { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pCardCode { get; set; }
        [DataMember]
        public string pRecType { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
