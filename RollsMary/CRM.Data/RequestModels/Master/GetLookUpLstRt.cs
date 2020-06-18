using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetLookUpLstRt : BaseListRt {
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pTitle { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }

}
