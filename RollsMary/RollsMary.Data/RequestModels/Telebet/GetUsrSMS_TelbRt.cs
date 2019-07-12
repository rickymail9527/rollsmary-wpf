using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetUsrSMS_TelbRt : BaseRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public long pCustomerRid { get; set; }
	}
}
