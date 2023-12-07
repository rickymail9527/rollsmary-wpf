using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetExpenseTypeRt : BaseListRt {
        [DataMember]
        public string pwExpenseCategory { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pwName { get; set; }

        [DataMember]
        public char? pwStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}
