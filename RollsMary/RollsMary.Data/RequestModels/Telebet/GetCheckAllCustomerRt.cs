using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCheckAllCustomerRt : BaseListRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pCustCName { get; set; }
	}
}
