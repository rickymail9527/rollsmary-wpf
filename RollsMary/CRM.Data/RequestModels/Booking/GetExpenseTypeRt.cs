using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetExpenseTypeRt : BaseListRt {
        [DataMember]
        public string pExpenseCategory { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }

}
