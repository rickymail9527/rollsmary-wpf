using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptReqRoomSummaryRt : BaseRt {
        [DataMember]
        public string pFilterXML { get; set; }
    }
}
