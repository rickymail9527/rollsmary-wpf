using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlTmpCredit_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlTmpCredit_ByRowIDResult wLst { get; set; }
    }
}