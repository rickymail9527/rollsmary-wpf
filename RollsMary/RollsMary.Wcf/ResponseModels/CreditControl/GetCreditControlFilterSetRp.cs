using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlFilterSetRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlFilterSetResult> wLst { get; set; }
    }
}