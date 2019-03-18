using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCustBlackListListRp : BaseListRp {

        [DataMember]
        public List<GetCustBlackListListResult> wLst { get; set; }
    }
}