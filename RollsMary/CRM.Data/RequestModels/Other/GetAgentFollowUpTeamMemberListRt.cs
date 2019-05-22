using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAgentFollowUpTeamMemberListRt : BaseListRt {
        [DataMember]
        public long pFollowUpRID { get; set; }      
        [DataMember]
        public long pTeamRID { get; set; }
        [DataMember]
        public string pIsInList { get; set; }        
    }
}
