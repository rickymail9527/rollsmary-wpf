using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	public class GetCustomerTelebetReservation_TelebetRp : BaseListRp {
		[DataMember]
		public List<GetCustomerTelebetReservation_TelebetResult> wLst { get; set; }
	}
}