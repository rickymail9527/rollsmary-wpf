using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerSumRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMarkerSumResult> wLst { get; set; }
    }
}