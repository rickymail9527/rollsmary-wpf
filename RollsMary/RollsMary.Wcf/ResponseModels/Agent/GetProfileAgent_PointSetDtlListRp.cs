using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetProfileAgent_PointSetDtlListRp : BaseListRp {
        [DataMember]
        public List<GetProfileAgent_PointSetDtlListResult> wLst { get; set; }
    }
}