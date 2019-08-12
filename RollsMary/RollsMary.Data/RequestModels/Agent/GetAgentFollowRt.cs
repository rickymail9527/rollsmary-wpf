using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentFollowRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

		[DataMember]
		public long pDeptRid { get; set; }

		[DataMember]
		public string pLineGrp { get; set; }

		[DataMember]
		public char? pStatus { get; set; }
	}
}