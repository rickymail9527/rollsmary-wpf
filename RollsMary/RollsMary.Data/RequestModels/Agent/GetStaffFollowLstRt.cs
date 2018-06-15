using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetStaffFollowLstRt : BaseListRt {

        [DataMember]
        public long pUsrRid { get; set; }

		[DataMember]
		public long pDeptRid { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
		public string pLineGrp { get; set; }

		[DataMember]
		public string pStatus { get; set; }

        [DataMember]
        public string pUsrName { get; set; }
    }
}