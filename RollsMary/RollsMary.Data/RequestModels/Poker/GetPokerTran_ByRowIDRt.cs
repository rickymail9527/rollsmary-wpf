using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerTran_ByRowIDRt : BaseListRt {


        [DataMember]
        public long pPokerTranRID { get; set; }


    }
}
