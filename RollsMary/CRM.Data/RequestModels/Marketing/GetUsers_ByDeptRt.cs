using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetUsers_ByDeptRt : BaseListRt {

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}