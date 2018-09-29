using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerTelebetBuyChipLogRp : BaseRp {
		[DataMember]
		public List<GetCustomerTelebetBuyChipLogResult> wLst { get; set; }
	}
}