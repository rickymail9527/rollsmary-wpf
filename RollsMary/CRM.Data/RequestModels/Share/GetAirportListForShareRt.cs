using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetAirportListForShareRt : BaseListRt {
        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pwCity { get; set; }
    }
}
