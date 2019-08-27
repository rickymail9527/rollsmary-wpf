using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerNewsRt : BaseListRt {
        [DataMember]
        public long? pPokerNewsRID { get; set; }

        [DataMember]
        public long? pPokerTranRID { get; set; }
    }
}
