using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerReturnProportionChartRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlMarkerReturnProportionChartResult> wLst { get; set; }
    }
}