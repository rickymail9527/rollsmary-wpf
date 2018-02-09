using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class SetCustomerChipMovementCentreRp : BaseRp {
		[DataMember]
		public List<SetCustomerChipMovementCentreResult> wLst { get; set; }

		[DataMember]
		public long? pRtnRowID { get; set; }

		[DataMember]
		public string pGuid { get; set; }

		[DataMember]
		public string pRtnCode { get; set; }

		[DataMember]
		public string pErrMessage { get; set; }
	}
}