using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerBetLimitSetByRowIDRt : BaseListRt {

        [DataMember]
        public long? pPokerBetLimitRID { get; set; }
    }
}
