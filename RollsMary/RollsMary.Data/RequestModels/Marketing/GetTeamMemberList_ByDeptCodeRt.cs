using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTeamMemberList_ByDeptCodeRt : BaseRt {
        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }


    }
}
