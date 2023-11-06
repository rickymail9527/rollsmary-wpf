using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranDtl_byInsRIDRt : BaseListRt {
        [DataMember]
        public long pPokerInsTranRID { get; set; }

    }
}
