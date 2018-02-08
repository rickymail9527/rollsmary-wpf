using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRoveDtlListRp : BaseListRp {

        [DataMember]
        public List<GetRoveDtlListResult> wLst { get; set; }
    }
}