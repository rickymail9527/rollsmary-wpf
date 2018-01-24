using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetServiceCoutnerListByHotelRt : BaseListRt {

        [DataMember]
        public string pHotelCodes { get; set; }
    }
}