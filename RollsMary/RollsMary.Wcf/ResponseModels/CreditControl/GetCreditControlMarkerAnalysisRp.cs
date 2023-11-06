using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerAnalysisRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerAnalysisResult> wLst { get; set; }
    }
}