using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {

	[DataContract]
	public class WriteCustTelebetLogRp : BaseRp {
		[DataMember]
		public long? pRtnCode { get; set; }

		[DataMember]
		public string pErrMessage { get; set; }
	}
}