using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class SetCustomerRt : BaseRt {

		[DataMember]
		public List<GetCustomer_ByRowID_TelebetResult> pCustomerData { get; set; }

		[DataMember]
		public List<GetUsrSMSGroupSet_TelbResult> pUsrSMSGroupSetData { get; set; }

		[DataMember]
		public List<GetUsrSMSTel_ByUser_TelbResult> pUsrSMSTel_ByUserData { get; set; }

	}
}
