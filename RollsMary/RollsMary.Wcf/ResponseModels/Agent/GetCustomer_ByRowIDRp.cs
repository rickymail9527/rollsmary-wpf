using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetCustomer_ByRowIDRp : BaseRp {

        [DataMember]
        public GetCustomer_ByRowIDResult wLst { get; set; }
    }
}