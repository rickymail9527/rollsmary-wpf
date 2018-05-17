using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPassengerDetailListByType_ShareRt : BaseListRt {
        [DataMember]
        public string pwType { get; set; }

        [DataMember]
        public string pwStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }
}
