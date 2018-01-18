using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetActivityLogRt : BaseListRt {
        [DataMember]
        public long pwBookingID { get; set; }

    }
}

