using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomCalendarSummaryRt : BaseRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
