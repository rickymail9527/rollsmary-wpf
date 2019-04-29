using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlCustWinLossTranListRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlCustWinLossTranListResult> wLst { get; set; }
    }
}