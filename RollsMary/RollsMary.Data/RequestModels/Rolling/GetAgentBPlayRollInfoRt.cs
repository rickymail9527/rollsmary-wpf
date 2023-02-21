using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
	[DataContract]
	public class GetAgentBPlayRollInfoRt : BaseRt {
		[DataMember]
		public int pCompNo { get; set; }

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pRollTranNo { get; set; }
		
	}
}
