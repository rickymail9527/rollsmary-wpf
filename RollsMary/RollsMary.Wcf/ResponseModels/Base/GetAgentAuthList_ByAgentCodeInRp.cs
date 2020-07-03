using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeInResult> wLst { get; set; }
    }
}