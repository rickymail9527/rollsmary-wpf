using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCasinoByPersonRt : BaseListRt {
        [DataMember]
        public long pPersonRID { get; set; }
    }
}
