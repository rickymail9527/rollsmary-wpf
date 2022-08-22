using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranAgentCapitalLstRt : BaseListRt {
        [DataMember]
        public long pPokerTranRID { get; set; }
    }
}
