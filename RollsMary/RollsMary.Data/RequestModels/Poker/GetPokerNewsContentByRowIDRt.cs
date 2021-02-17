using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerNewsContentByRowIDRt : BaseListRt {
        [DataMember]
        public long? pPokerNewsContentRID { get; set; }
    }
}
