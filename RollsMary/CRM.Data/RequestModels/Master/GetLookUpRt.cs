using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetLookUpRt : BaseListRt
    {
        [DataMember]
        public string pwType { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pwTitle { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }

}
