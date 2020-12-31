using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetShowRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

    }
}
