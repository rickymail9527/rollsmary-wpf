using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
	[DataContract]
	public class GetTranLogDetailRt : BaseRt {

		[DataMember]
		public long pTranLogRowID { get; set; }
	}
}
