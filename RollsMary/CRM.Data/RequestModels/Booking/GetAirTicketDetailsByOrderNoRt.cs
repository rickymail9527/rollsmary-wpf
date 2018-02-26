using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAirTicketDetailsByOrderNoRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

    }
}

