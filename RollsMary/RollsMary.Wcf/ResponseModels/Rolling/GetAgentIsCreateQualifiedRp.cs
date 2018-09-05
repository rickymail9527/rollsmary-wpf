using RollsMary.Data.DataContext.RollingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetAgentIsCreateQualifiedRp : BaseRp {
        [DataMember]
        public GetAgentIsCreateQualifiedResult wResult { get; set; }
    }
}