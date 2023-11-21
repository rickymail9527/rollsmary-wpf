using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranDtlRt : BaseListRt {
        [DataMember]
        public long pPokerInsTranRID { get; set; }
        [DataMember]
        public long pPokerInsTranDtlRID { get; set; }
        [DataMember]
        public string pRecStatus { get; set; }
    }
}
