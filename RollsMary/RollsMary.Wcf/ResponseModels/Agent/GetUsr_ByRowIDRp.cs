using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetUsr_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetUsr_ByRowIDResult wLst { get; set; }
    }
}