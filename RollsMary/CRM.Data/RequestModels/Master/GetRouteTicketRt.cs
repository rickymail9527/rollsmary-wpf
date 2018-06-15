using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    public class GetRouteTicketRt : BaseListRt
    {

        [DataMember]
        public long pwRouteId { get; set; }

        [DataMember]
        public string pwTicketType { get; set; }

        [DataMember]
        public string pwStatus { get; set; }
    }
}
