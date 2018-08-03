using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentRollingFlowRp : BaseListRp {

        [DataMember]
        public List<GetAgentRollingFlowResult> wLst { get; set; }
    }
}