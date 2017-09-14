using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetExpenseType_ShareRt : BaseListRt
    {
        [DataMember]
        public string pwExpenseCategory { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}
