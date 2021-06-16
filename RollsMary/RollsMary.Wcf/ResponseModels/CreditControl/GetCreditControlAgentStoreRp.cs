using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentStoreRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentStoreResult> wLst { get; set; }
    }
}