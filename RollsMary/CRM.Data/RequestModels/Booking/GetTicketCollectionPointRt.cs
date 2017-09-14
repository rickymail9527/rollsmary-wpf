using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketCollectionPointRt : BaseListRt {

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string @pBookingType { get; set; }
    }

}
