
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranRt : BaseListRt {


        [DataMember]
        public long pPokerTranRID { get; set; }


    }
}
