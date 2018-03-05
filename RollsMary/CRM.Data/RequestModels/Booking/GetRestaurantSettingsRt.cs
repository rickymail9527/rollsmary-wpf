using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRestaurantSettingsRt : BaseListRt {
        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
