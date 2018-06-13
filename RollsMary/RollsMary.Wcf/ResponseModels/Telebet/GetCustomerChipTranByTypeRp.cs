using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranByTypeRp : BaseListRp {
		[DataMember]
		public List<GetCustomerChipTranByTypeResult> wLst { get; set; }
	}
}