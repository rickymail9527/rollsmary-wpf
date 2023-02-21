using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerAgentRollDtl_ByRowIDRt : BaseListRt {

        [DataMember]
        public long pPokerAgentRollRID { get; set; }

    }
}
