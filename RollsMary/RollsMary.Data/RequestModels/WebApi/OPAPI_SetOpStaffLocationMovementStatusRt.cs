using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOpStaffLocationMovementStatusRt : BaseRt {
        [DataMember]
        public long? staff_location_movement_rid { get; set; }
        [DataMember]
        public string duty_location { get; set; }
        [DataMember]
        public string duty_site_code { get; set; }
        [DataMember]
        public string status { get; set; }
        [DataMember]
        public string reject_reason { get; set; }
    }
}
