using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetNonTeamMemberListRt : BaseListRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long pTeamID { get; set; }


        [DataMember]
        public long pDeptRid { get; set; }
    }
}
