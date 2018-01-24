using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTravelInvoiceByBookingIdRt : BaseListRt {

        [DataMember]
        public long pBookingRid { get; set; } 

    }
}