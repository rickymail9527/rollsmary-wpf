using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {

	[DataContract]
	public class SetGiftTranRedemptionCentreRp : BaseListRp {

		[DataMember]
		public List<SetGiftTranRedemptionCentreResult> wLst { get; set; }

	}
}