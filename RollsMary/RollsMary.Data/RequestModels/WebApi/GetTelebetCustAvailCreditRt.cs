using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class GetTelebetCustAvailCreditRt : BaseListRt {
		[DataMember]
		public long pCustomerRid { get; set; }
	}
}
