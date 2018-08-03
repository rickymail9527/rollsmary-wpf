using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgentListByFilterSetRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAgentListByFilterSetResult> wLst { get; set; }
    }
}