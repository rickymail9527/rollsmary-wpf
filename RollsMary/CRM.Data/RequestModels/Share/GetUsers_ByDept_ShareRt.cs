using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetUsers_ByDept_ShareRt : BaseListRt {

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}