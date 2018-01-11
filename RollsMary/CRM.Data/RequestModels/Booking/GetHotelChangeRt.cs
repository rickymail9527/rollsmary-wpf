using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeRt {
        [DataMember]
        public long RowId { get; set; }
    }
}
