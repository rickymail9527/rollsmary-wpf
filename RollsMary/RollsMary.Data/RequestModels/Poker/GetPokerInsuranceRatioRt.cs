
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerInsuranceRatioRt : BaseListRt {
        [DataMember]
        public long pPokerTranRID { get; set; }

        [DataMember]
        public long pPokerInsTranRID { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}
