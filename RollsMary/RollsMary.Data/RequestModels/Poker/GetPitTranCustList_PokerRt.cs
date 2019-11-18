using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPitTranCustList_PokerRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
