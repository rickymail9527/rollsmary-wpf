using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
	public class SetAgentFollowInfoRp : BaseRp {
		[DataMember]
		public SetAgentFollowInfoResult wResult { get; set; }
	}
}