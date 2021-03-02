using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class TelebetGameOpFundInOutRt : BaseListRt {

		[DataMember]
		public long pSessionID { get; set; }

		[DataMember]
		public long pTranNo { get; set; }

		[DataMember]
		public string pActionType { get; set; }

		[DataMember]
		public string pthirdPartyCompCode { get; set; }

		[DataMember]
		public string pthirdPartyUserID { get; set; }

		[DataMember]
		public string pCurrCode { get; set; }

		[DataMember]
		public decimal pAmount { get; set; }
	}
}
