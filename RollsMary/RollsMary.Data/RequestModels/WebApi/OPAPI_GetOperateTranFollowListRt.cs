using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_GetOperateTranFollowListRt : BaseRt {
        [DataMember]
        public long? follow_by { get; set; }
        //[DataMember]
        //public System.DateTime date { get; set; }
        //[DataMember]
        //public int? shift { get; set; }
        [DataMember]
        public string type { get; set; }
    }
}