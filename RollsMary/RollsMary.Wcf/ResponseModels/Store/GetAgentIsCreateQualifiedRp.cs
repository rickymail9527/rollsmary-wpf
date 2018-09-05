using RollsMary.Data.DataContext.StoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetAgentIsCreateQualifiedRp : BaseRp {
        [DataMember]
        public GetAgentIsCreateQualifiedResult wResult { get; set; }
    }
}