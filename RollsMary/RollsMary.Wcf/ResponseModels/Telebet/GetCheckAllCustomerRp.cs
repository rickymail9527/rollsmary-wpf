using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCheckAllCustomerRp : BaseRp {
		[DataMember]
		public int wRecordCount { get; set; }
	}
}