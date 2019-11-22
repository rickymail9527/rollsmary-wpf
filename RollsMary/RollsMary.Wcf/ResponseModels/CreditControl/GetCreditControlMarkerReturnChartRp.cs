using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerReturnChartRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlMarkerReturnChartResult> wLst { get; set; }
    }
}