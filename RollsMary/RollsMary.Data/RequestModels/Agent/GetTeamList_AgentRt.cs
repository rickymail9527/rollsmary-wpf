using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetTeamList_AgentRt : BaseRt {

        [DataMember]
        public string pTeamName { get; set; }

		[DataMember]
		public long pDeptRID { get; set; }

		[DataMember]
		public string pDeptCode { get; set; }

		[DataMember]
		public string pLineGrp { get; set; }

		[DataMember]
		public string pStatus { get; set; }

		
	}
}