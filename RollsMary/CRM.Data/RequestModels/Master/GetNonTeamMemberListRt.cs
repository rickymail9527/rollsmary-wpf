using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetNonTeamMemberListRt : BaseListRt {
        
        [DataMember]
        public long pTeamID { get; set; }


        [DataMember]
        public long pDeptRid { get; set; }
    }
}
