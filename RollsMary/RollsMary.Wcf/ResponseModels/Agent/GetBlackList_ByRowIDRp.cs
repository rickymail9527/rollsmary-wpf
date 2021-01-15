using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackList_ByRowIDRp : BaseRp {

        [DataMember]
        public GetBlackList_ByRowIDResult wLst { get; set; }
    }
}