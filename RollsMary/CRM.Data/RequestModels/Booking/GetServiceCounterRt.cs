using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetServiceCounterRt : BaseListRt
    {
        [DataMember]
        public string pDefaultHotelCode { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }

}
