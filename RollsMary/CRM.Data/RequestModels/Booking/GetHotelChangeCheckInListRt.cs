using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelChangeCheckInListRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pAction { get; set; }
        
    }

}
