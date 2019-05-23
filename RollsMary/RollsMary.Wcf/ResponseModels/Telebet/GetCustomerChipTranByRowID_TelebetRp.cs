using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranByRowID_TelebetRp : BaseRp {
		[DataMember]
		public GetCustomerChipTranByRowID_TelebetResult wData { get; set; }
	}
}