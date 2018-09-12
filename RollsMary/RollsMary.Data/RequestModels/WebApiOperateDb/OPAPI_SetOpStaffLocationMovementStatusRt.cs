using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_SetOpStaffLocationMovementStatusRt : BaseRt {
        [DataMember]
        public long? pOpStaffLocationMovementRid { get; set; }
        [DataMember]
        public string pDutyLocation { get; set; }
        [DataMember]
        public string pDutySiteCode { get; set; }
        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pRejectReason { get; set; }
    }
}