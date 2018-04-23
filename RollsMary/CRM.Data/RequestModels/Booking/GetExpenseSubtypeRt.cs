using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetExpenseSubtypeRt : BaseListRt {
        [DataMember]
        public long wExpenseTypeId { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }
}
