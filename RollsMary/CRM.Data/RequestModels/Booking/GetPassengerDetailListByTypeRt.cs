using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerDetailListByTypeRt : BaseListRt {
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}
