using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetTelbCustCreditRt : BaseRt {

		[DataMember]
		public string pTelbCustId { get; set; }
	}
}
