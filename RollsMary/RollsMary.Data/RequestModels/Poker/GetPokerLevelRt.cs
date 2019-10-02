using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerLevelRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
