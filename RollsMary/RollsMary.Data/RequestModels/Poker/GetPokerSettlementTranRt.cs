using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerSettlementTranRt : BaseListRt {
        [DataMember]
        public long? pPokerTranRID { get; set; }



    }
}
