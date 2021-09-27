using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class SetGunnerType_TelebetRt : BaseListRt {

		[DataMember]
		public long pSessionID { get; set; }

		[DataMember]
		public long pRollTranID { get; set; }

		[DataMember]
		public char pIsSCGunner { get; set; }
	}
}
