using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetUsrSMSTel_ByUserRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_ByUserResult> wLst { get; set; }
    }
}