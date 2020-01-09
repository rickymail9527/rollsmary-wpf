using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranCentreRequestByRowIDRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}