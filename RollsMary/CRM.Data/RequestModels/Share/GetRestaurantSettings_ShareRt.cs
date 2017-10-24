using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRestaurantSettings_ShareRt : BaseListRt {
        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
