using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTeamMemberListRt : BaseListRt {
        
        [DataMember]
        public long pTeamRid { get; set; }
    }
}
