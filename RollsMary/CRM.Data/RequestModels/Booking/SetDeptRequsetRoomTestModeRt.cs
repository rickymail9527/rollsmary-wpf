using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptRequsetRoomTestModeRt : BaseRt {
        [DataMember]
        public long pUpdBy { get; set; }
    }
}
