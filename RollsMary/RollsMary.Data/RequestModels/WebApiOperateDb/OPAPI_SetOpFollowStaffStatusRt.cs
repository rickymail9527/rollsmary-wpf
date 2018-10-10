
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_SetOpFollowStaffStatusRt : BaseRt {

        [DataMember]
        public long? pFollowBy { get; set; }
        //[DataMember]
        //public System.DateTime pDate { get; set; }
        //[DataMember]
        //public int? pShift { get; set; }
        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pRejectReason { get; set; }
        [DataMember]
        public string pRemark { get; set; }
    }
}
