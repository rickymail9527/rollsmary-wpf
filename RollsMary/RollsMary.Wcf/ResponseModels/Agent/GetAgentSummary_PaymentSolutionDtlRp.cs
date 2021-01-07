using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
	[DataContract]
	public class GetAgentSummary_PaymentSolutionDtlRp : BaseRp {

		[DataMember]
		public List<GetAgentSummary_PaymentSolutionDtlResult> wLst { get; set; }
	}
}