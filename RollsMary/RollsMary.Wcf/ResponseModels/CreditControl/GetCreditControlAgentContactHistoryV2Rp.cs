using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactHistoryV2Rp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentContactHistoryV2Result> wLst { get; set; }
    }
}