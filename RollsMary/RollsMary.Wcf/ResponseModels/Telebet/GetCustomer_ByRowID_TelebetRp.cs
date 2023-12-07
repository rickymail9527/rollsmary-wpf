using RollsMary.Data.DataContext.TelebetContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
	[DataContract]
	public class GetCustomer_ByRowID_TelebetRp : BaseRp {
		[DataMember]
		public GetCustomer_ByRowID_TelebetResult wLst { get; set; }
	}
}