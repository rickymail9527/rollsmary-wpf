using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomTestModeRt : BaseRt {
        [DataMember]
        public string pRequestDept { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
