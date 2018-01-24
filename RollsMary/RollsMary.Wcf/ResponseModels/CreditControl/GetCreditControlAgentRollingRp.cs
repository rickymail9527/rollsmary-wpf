using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgentRollingRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAgentRollingResult> wLst { get; set; }
    }
}