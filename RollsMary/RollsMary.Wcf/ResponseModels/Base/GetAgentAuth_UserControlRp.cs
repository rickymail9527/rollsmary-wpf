using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentAuth_UserControlRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuth_UserControlResult> wLst { get; set; }
    }
}