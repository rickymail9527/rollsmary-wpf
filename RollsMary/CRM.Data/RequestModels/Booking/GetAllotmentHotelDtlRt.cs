using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAllotmentHotelDtlRt : BaseListRt {

        [DataMember]
        public long pwAllotmentHotelRid { get; set; }
        
    }
}