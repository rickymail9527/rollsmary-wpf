using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerAnalysisChartRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerAnalysisChartResult> wLst { get; set; }
    }
}