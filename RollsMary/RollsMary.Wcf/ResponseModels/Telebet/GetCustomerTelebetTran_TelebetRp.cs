using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	public class GetCustomerTelebetTran_TelebetRp : BaseListRp {
		[DataMember]
		public List<GetCustomerTelebetTran_TelebetResult> wLst { get; set; }
	}
}