using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetIOURejectLogRp : BaseRp {

        [DataMember]
        public GetIOURejectLogResult wLst { get; set; }
    }

}