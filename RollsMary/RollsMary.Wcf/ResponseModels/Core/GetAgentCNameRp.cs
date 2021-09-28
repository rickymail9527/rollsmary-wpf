using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class GetAgentCNameRp : BaseListRp {

        [DataMember]
        public List<GetAgentCNameResult> wLst { get; set; }
    }
}