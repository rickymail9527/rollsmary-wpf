using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerNewsGroupRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }
        [DataMember]
        public long? pPokerNewsRID { get; set; }

        [DataMember]
        public string pGroup { get; set; }
    }
}
