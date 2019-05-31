using RollsMary.Data.DataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTran_ByInsTranRIDRp : BaseListRp {

        [DataMember]
        public GetPokerInsuranceTran_ByInsTranRIDResult wResult { get; set; }
    }

}
