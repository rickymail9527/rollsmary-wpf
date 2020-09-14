using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetSunPosExpTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetSunPosExpTranDtlResult> wLst { get; set; }
    }
}