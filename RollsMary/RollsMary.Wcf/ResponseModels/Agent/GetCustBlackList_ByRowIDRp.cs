using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCustBlackList_ByRowIDRp : BaseRp {

        [DataMember]
        public GetCustBlackList_ByRowIDResult wLst { get; set; }
    }
}