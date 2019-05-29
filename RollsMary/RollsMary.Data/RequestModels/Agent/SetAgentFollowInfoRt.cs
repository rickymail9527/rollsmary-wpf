using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
	[DataContract]
	public class SetAgentFollowInfoRt : BaseListRt {

		[DataMember]
		public List<GetAgentFollowResult> pData { get; set; }

		[DataMember]
		public List<GetAgentFollowDtlResult> pDataDtl { get; set; }

		[DataMember]
		public long pUpdBy { get; set; }

	}
}
