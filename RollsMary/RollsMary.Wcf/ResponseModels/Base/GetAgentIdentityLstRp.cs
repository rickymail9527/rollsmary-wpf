using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentIdentityLstRp : BaseListRp {

        [DataMember]
        public List<GetAgentIdentityLstResult> wLst { get; set; }
    }
}