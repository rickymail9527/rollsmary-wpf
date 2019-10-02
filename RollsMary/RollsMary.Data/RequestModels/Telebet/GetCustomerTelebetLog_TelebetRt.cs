using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerTelebetLog_TelebetRt : BaseListRt {

		[DataMember]
		public int pCompNo { get; set; }

		[DataMember]
		public string pLineGrp { get; set; }
	}
}
