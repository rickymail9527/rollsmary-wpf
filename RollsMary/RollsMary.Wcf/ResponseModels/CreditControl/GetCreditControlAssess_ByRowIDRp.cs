using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAssess_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlAssess_ByRowIDResult wLst { get; set; }
    }
}