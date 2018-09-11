using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
	public partial class GetAgentFollowDtlResult {

		[DataMember]
		public char RecordState { get; set; }
    }
}
