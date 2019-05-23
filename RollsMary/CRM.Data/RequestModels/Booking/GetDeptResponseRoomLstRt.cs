using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptResponseRoomLstRt : BaseRt {
        [DataMember]
        public long? pDeptReqRoomRid { get; set; }
    }
}
