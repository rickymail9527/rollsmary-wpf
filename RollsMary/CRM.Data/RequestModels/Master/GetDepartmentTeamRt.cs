using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetDepartmentTeamRt : BaseListRt
    {
        [DataMember]
        public string wCode { get; set; }
        [DataMember]
        public string wDepartment { get; set; }
        [DataMember]
        public string wName { get; set; }
        [DataMember]
        public string wRegion { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        
    }

}
