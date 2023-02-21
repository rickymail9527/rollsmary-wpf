using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTran_ByInsTranRIDRt : BaseListRt {
        [DataMember]
        public long pPokerInsTranRID { get; set; }
    }
}
