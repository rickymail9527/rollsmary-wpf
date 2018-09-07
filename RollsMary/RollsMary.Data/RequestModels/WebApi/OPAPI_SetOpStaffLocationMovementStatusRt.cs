using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOpStaffLocationMovementStatusRt : BaseRt {
        [DataMember]
        public long? rowid { get; set; }
        [DataMember]
        public string status { get; set; }
        [DataMember]
        public string reject_reason { get; set; }
    }
}
