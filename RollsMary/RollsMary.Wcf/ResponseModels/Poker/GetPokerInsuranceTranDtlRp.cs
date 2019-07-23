using RollsMary.Data.DataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranDtlRp : BaseListRp {

        [DataMember]
        public GetPokerInsuranceTranDtlResult wResult { get; set; }
    }

}
