using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerSummaryDtlRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerSummaryDtlResult> wLst { get; set; }
    }
}