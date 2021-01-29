using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
	[DataContract]
	public class SetAgentExtRt : BaseListRt {

		[DataMember]
		public List<GetAgentExtByAgentCodeInResult> pData { get; set; }

		[DataMember]
		public List<GetTranLogDetailResult> pTranLogDetail { get; set; }
	}
}
