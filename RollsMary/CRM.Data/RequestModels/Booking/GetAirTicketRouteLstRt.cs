using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking
{
    [DataContract]
    public class GetAirTicketRouteLstRt : BaseListRt {
        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pTypeRid { get; set; }
    }
}