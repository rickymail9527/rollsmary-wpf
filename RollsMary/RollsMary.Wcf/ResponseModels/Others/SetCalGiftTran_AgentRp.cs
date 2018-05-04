using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {

	[DataContract]
	public class SetCalGiftTran_AgentRp : BaseListRp {

		[DataMember]
		public List<SetCalGiftTran_AgentResult> wLst { get; set; }

	}
}