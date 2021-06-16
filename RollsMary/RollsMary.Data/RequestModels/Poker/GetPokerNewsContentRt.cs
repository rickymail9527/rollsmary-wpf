using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerNewsContentRt : BaseListRt {
        [DataMember]
        public long? pPokerNewsContentRID { get; set; }

        [DataMember]
        public long? pPokerNewsRID { get; set; }

        [DataMember]
        public string pLang { get; set; }
    }
}
