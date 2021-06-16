using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GenPokerInsuranceRatioLstRt : BaseListRt {
        [DataMember]
        public long pPokerTranRid { get; set; }
    }
}
