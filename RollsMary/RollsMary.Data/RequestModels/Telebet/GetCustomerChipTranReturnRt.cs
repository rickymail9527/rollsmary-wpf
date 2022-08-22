using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranReturnRt : BaseListRt {

		[DataMember]
		public string pRefNo { get; set; }
	}
}
