using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetTeamMemberListByAgentRt : BaseRt {

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public long pDeptRid { get; set; }

		[DataMember]
        public long pTeamRid { get; set; }
		
	}
}