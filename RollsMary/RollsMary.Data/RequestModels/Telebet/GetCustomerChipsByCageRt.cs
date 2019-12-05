using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerChipsByCageRt : BaseRt {

		[DataMember]
		public long? pCustomerRid { get; set; }

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pLocationGrp { get; set; }

		[DataMember]
		public string pCurrCode { get; set; }
	}
}
