using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomFollowQueryRt : BaseRt {
        [DataMember]
        public long pUserRID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
