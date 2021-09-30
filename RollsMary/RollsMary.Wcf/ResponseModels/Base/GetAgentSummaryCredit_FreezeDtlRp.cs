using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentSummaryCredit_FreezeDtlRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_FreezeDtlResult> wLst { get; set; }
    }
}