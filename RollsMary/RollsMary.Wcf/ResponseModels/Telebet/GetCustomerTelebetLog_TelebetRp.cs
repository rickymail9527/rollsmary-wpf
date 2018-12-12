using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerTelebetLog_TelebetRp : BaseListRp {
		[DataMember]
		public List<GetCustomerTelebetLog_TelebetResult> wLst { get; set; }
	}
}