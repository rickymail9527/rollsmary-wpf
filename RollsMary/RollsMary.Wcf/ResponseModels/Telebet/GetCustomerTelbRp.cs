using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerTelbRp : BaseListRp {
		[DataMember]
		public List<GetCustomerTelbResult> wLst { get; set; }
	}
}