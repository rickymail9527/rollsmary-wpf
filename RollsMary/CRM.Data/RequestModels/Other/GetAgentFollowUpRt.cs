using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAgentFollowUpRt : BaseListRt {        
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long pDeptRID { get; set; }
        [DataMember]
        public long pTeamRID { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }        
    }
}
