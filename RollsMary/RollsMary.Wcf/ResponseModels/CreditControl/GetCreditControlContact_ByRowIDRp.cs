using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlContact_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlContact_ByRowIDResult wLst { get; set; }
    }
}