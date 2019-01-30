using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlRollingChartRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlRollingChartResult> wLst { get; set; }
    }
}