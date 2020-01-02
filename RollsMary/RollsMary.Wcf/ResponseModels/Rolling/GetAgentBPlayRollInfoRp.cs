using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
	public class GetAgentBPlayRollInfoRp : BaseListRp {
		[DataMember]
		public List<GetAgentBPlayRollInfoResult> wLst { get; set; }
	}
}