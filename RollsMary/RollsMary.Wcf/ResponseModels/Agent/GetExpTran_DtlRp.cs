using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetExpTran_DtlRp : BaseListRp {

        [DataMember]
        public List<GetExpTran_DtlResult> wLst { get; set; }
    }
}