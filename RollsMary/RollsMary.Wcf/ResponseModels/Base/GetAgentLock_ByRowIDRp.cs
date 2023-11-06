using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentLock_ByRowIDRp : BaseListRp {

        [DataMember]
        public List<GetAgentLock_ByRowIDResult> wLst { get; set; }
    }
}