using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRestaurantSettingByName_ShareRt : BaseListRt {
        [DataMember]
        public string pRestaurantName { get; set; }

        [DataMember]
        public long pRowId { get; set; }
    }
}
