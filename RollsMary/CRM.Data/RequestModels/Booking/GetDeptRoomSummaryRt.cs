using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomSummaryRt {
        [DataMember]
        public GetDeptReqRoomSummaryRt pSummaryRt { get; set; }

        [DataMember]
        public GetDeptRoomRequestSummaryLstRt pSummaryLstRt { get; set; }

        [DataMember]
        public GetDeptRoomCalendarSummaryRt pCalendarSummaryRt { get; set; }

        [DataMember]
        public GetDeptRoomWeekCalendarSummaryRt pWeekSummaryRt { get; set; }

        [DataMember]
        public string pIp { get; set; }
    }

    [DataContract]
    public class GetDeptReqRoomSummaryRt : BaseRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }
    }

    [DataContract]
    public class GetDeptRoomRequestSummaryLstRt : BaseListRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }
    }

    [DataContract]
    public class GetDeptRoomCalendarSummaryRt : BaseRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

    [DataContract]
    public class GetDeptRoomWeekCalendarSummaryRt : BaseRt {
        [DataMember]
        public string pTime { get; set; }

        [DataMember]
        public string pFilterXML { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
