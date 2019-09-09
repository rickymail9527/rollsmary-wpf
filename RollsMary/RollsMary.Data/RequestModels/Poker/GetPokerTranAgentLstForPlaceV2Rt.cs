using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstForPlaceV2Rt : BaseListRt {
        [DataMember]
        public long? pPokerTranRID { get; set; }

    }
}
