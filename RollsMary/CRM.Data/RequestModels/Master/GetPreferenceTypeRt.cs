using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPreferenceTypeRt : BaseListRt {
        [DataMember]
        public string pStatus { get; set; }
    }

}
