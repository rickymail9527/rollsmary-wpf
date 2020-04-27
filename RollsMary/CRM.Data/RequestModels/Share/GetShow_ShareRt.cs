using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetShow_ShareRt : BaseListRt
    {
        [DataMember]
        public string pwName { get; set; }      

        [DataMember]
        public string pwStatus { get; set; }

        [DataMember]
        public string pLangcd { get; set; }

    }
}
