using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomRequestSummaryLstRt : BaseListRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }
    }
}
