using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlPenaltyProblem_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlPenaltyProblem_ByRowIDResult wLst { get; set; }
    }
}