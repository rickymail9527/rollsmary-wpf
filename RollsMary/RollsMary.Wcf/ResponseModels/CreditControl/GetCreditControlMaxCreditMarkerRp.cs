using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMaxCreditMarkerRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlMaxCreditMarkerResult> wLst { get; set; }
    }
}