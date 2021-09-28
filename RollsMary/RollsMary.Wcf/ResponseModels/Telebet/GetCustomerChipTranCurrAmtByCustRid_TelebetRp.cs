using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranCurrAmtByCustRid_TelebetRp : BaseListRp {
		[DataMember]
		public List<GetCustomerChipTranCurrAmtByCustRid_TelebetResult> wLst { get; set; }
	}
}