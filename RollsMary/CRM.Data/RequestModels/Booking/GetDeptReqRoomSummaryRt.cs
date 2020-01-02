using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptReqRoomSummaryRt : BaseRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }
    }
}
