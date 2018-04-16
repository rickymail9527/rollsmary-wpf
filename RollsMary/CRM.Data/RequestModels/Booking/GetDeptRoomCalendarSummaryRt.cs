using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomCalendarSummaryRt : BaseListRt {
        [DataMember]
        public string pFilterXML { get; set; }
    }
}
