using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
	public class SetAgentContactMethodRp : BaseRp {
		[DataMember]
		public SetAgentContactMethodResult wResult { get; set; }
	}
}