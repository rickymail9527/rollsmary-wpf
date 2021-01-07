using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlCreditSumRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlCreditSumResult> wLst { get; set; }
    }
}