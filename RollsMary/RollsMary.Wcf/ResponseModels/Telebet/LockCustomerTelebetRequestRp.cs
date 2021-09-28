using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class LockCustomerTelebetRequestRp : BaseRp {
		[DataMember]
		public bool pResult { get; set; }

		[DataMember]
		public string pRtnCode { get; set; }

		[DataMember]
		public string pErrMessage { get; set; }
	}
}