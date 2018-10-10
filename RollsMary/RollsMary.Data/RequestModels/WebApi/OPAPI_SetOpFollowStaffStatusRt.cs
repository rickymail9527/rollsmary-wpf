using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOpFollowStaffStatusRt : BaseRt {

        [DataMember]
        public long? follow_by { get; set; }
        //[DataMember]
        //public System.DateTime date { get; set; }
        //[DataMember]
        //public int? shift { get; set; }
        [DataMember]
        public string status { get; set; }
        [DataMember]
        public string reject_reason { get; set; }
        [DataMember]
        public string remark { get; set; }
    }
}
