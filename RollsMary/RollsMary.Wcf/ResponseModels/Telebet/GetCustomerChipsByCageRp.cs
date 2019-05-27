using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerChipsByCageRp : BaseListRp {
		[DataMember]
		public List<GetCustomerChipsByCageResult> wLst { get; set; }
	}
}