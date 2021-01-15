using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlNotice_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlNotice_ByRowIDResult wLst { get; set; }
    }
}