using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranByCustRidRp : BaseListRp {
		[DataMember]
		public List<GetCustomerChipTranByCustRidResult> wLst { get; set; }
	}
}