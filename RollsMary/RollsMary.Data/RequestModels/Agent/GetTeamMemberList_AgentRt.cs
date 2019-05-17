using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetTeamMemberList_AgentRt : BaseRt {

        [DataMember]
        public long pTeamRid { get; set; }
		
	}
}