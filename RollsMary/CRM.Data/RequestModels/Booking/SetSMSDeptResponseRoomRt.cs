using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetSMSDeptResponseRoomRt : BaseRt {
        [DataMember]
        public long pDeptRespRoomRid { get; set; }

        [DataMember]
        public string pMessage { get; set; }
    }
}
