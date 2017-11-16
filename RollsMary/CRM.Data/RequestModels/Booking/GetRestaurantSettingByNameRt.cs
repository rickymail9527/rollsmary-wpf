using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRestaurantSettingByNameRt : BaseListRt {
        [DataMember]
        public string pRestaurantName { get; set; }

        [DataMember]
        public long pRowId { get; set; }
    }
}
