using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTranCentreRequestRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }



    }
}
