using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetExpenseSubtype_ShareRt : BaseListRt
    {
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
