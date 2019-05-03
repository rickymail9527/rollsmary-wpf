using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranCentreResponse_ByRowIDRt : BaseListRt {
        [DataMember]
        public long pPokerTranCentreRID { get; set; }
    }
}
