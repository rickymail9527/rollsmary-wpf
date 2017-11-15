using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerSummaryRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerSummaryResult> wLst { get; set; }
    }
}