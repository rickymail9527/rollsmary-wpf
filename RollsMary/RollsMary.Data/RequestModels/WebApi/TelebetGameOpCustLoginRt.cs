using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class TelebetGameOpCustLoginRt : BaseListRt {

		[DataMember]
		public string pthirdPartyCompCode { get; set; }

		[DataMember]
		public string pthirdPartyUserID { get; set; }

		[DataMember]
		public string pthirdPartyUserDesc { get; set; }

		[DataMember]
		public string pthirdPartyUserTelSms { get; set; }
		
	}
}
