using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class GetAgentByAgentCodeRt : BaseListRt {

		[DataMember]
		public string pLineGrp { get; set; }

		[DataMember]
		public string pAgentCode { get; set; }

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public int pCompNo { get; set; }
		
		[DataMember]
		public long pUserRid { get; set; }
		
		[DataMember]
		public string pIncludeTerminate { get; set; }

		[DataMember]
		public string pLocation { get; set; }
		
	}
}
