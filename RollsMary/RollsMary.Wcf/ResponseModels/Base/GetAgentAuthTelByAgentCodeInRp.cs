using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentAuthTelByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthTelByAgentCodeInResult> wLst { get; set; }
    }
}