using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class SetCustomerRt : BaseRt {
		[DataMember]
		public List<GetCustomer_ByRowID_WebApiResult> pCustomerData { get; set; }

		[DataMember]
		public List<GetUsrSMSGroupSet_WebApiResult> pUsrSMSGroupSetData { get; set; }

		[DataMember]
		public List<GetUsrSMSTel_ByUser_WebApiResult> pUsrSMSTel_ByUserData { get; set; }
	}
}
