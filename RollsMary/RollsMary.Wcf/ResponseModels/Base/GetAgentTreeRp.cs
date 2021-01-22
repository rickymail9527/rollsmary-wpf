using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentTreeRp : BaseListRp {

        [DataMember]
        public List<GetAgentTreeResult> wLst { get; set; }
    }
}