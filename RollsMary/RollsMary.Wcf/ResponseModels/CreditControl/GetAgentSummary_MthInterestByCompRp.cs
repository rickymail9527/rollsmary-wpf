using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentSummary_MthInterestByCompRp : BaseListRp  {

        [DataMember]
        public List<GetAgentSummary_MthInterestByCompResult> wLst { get; set; }
    }
}