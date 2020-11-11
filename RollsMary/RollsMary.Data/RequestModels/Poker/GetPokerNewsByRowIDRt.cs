using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerNewsByRowIDRt : BaseListRt {
        [DataMember]
        public long? pPokerNewsRID { get; set; }
    }
}
