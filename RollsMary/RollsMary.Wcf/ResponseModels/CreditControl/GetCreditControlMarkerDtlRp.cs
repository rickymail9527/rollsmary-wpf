using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerDtlRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerDtlResult> wLst { get; set; }
    }
}