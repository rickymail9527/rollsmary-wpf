using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class GetPokerAgentRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
