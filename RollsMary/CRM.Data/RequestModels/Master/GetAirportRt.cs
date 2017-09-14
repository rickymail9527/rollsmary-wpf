using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAirportRt : BaseListRt
    {
        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pwCity { get; set; }

        [DataMember]
        public string pLangcd { get; set; }

        [DataMember]
        public string pwStatus { get; set; }

    }

}
