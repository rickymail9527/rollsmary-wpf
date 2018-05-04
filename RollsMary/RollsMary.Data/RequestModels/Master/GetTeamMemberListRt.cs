using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetTeamMemberListRt : BaseListRt {
        
        [DataMember]
        public long pTeamRid { get; set; }
    }
}
