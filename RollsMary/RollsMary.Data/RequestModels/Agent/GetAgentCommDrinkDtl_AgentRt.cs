using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Agent {
	[DataContract]
	public class GetAgentCommDrinkDtl_AgentRt : BaseListRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pYearMth { get; set; }

		[DataMember]
		public string pCurrCode { get; set; }

		[DataMember]
		public string pType { get; set; }
	}
}
