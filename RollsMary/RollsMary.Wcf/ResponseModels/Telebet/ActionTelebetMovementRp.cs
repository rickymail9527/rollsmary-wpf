using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class ActionTelebetMovementRp : BaseRp {
		[DataMember]
		public string pRtnCode { get; set; }

		[DataMember]
		public string pErrMessage { get; set; }
	}
}