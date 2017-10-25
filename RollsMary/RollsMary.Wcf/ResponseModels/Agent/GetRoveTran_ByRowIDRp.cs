using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetRoveTran_ByRowIDRp : BaseRp {

        [DataMember]
        public GetRoveTran_ByRowIDResult wLst { get; set; }
    }
}