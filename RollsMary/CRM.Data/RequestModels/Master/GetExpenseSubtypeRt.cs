using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetExpenseSubtypeRt : BaseListRt {
        [DataMember]
        public long? pwExpenseTypeId { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }
}
