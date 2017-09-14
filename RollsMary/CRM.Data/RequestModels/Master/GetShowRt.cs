using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShowRt : BaseListRt {
        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public string pwStatus { get; set; }

        [DataMember]
        public string pLangcd { get; set; }

    }
}
