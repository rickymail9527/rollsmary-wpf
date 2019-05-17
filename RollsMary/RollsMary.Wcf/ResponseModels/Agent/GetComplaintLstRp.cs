using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetComplaintLstRp : BaseListRp {

        [DataMember]
        public List<GetComplaintLstResult> wLst { get; set; }
    }
}