using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetCapitalTranDtl_ByCompRp : BaseListRp {

        [DataMember]
        public List<GetCapitalTranDtl_ByCompResult> wLst { get; set; }
    }
}