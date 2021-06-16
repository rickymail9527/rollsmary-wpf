using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetJunketLstRp : BaseListRp {

        [DataMember]
        public List<GetJunketLstResult> wLst { get; set; }
    }
}