using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Agent {
	[DataContract]
	public class GetAgentExpCreditRp : BaseListRp {

		[DataMember]
		public List<GetAgentExpCreditResult> wLst { get; set; }
	}
}