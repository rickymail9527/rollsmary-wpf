using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetRoveRp : BaseRp {

        [DataMember]
        public SetRoveResult wResult { get; set; }
    }
}