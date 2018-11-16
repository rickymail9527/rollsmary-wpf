using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetTelbCustCreditRp : BaseRp {
		[DataMember]
		public decimal wTelbAvailCredit { get; set; }
	}
}