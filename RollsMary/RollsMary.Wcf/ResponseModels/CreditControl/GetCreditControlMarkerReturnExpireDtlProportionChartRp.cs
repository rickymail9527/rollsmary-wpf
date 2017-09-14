using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerReturnExpireDtlProportionChartRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlMarkerReturnExpireDtlProportionChartResult> wLst { get; set; }
    }
}