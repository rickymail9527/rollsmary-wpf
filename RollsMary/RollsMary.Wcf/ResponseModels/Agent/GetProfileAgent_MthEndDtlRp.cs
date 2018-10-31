using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndDtlRp : BaseListRp {
        [DataMember]
        public GetProfileAgent_MthEndDtlResult wLst { get; set; }
    }
}