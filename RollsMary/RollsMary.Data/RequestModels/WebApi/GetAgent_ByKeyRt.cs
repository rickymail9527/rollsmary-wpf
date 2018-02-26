using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class GetAgent_ByKeyRt : BaseListRt {
		[DataMember]
		public string pAgentCodeIn { get; set; }
	}
}
