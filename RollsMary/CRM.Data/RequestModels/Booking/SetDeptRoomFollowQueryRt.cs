using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRoomFollowQueryRt : BaseRt {
        [DataMember]
        public long pUserRID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public long[] pFollowUser { get; set; }
    }
}
