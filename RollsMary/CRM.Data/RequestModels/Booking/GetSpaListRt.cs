using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetSpaListRt : BaseListRt {
        [DataMember]
        public string pStatus { get; set; }
    }
}
