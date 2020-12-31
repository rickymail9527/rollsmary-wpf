using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.ComponentModel;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_PermitRp : BaseListRp {

        [DataMember]
        [Description("<br> - Result Code (eg. 6000, 6001)<br> - Result Msg (eg. 戶口不存在, 非法查詢 )")]
        public List<GetAgentSummary_PermitResult> wData { get; set; }
    }
}