using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentListV2Rp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentListV2Result> wLst { get; set; }
    }
}