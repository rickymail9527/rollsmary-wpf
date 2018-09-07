using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_GetOpFollowStaffInfoListRt : BaseRt {
        [DataMember]
        public long? pFollowBy { get; set; }
        [DataMember]
        public System.DateTime pDate { get; set; }
        [DataMember]
        public int? pShift { get; set; }
    }
}
