using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetDepartment_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetDepartment_ByRowIDResult wData { get; set; }
    }
}