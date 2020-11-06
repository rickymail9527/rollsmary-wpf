using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranByCustRidRt : BaseRt {

		[DataMember]
		public long pCustomerRid { get; set; }
	}
}
