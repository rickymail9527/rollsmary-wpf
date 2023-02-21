using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetChkDuplicateCustomerRp : BaseRp {
		[DataMember]
		public int wRecordCount { get; set; }
	}
}