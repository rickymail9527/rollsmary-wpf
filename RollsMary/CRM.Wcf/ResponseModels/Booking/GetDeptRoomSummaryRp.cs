using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomSummaryRp {
        [DataMember]
        public GetDeptReqRoomSummaryRp SummaryRp { get; set; }

        [DataMember]
        public GetDeptRoomRequestSummaryLstRp SummaryLstRp { get; set; }

        [DataMember]
        public GetDeptRoomCalendarSummaryRp CalendarSummaryRp { get; set; }

        [DataMember]
        public GetDeptRoomWeekCalendarSummaryRp WeekSummaryRp { get; set; }
    }

    [DataContract]
    public class GetDeptReqRoomSummaryRp : BaseRp {
        [DataMember]
        public int wUnFollowedQty { get; set; }

        [DataMember]
        public int wUnCompletedQty { get; set; }

        [DataMember]
        public int wUnGetKeyQty { get; set; }
    }

    [DataContract]
    public class GetDeptRoomRequestSummaryLstRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomRequestSummaryLstResult> wLst { get; set; }
    }

    [DataContract]
    public class GetDeptRoomCalendarSummaryRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomCalendarSummaryResult> wLst { get; set; }
    }

    [DataContract]
    public class GetDeptRoomWeekCalendarSummaryRp : BaseRp {
        [DataMember]
        public List<GetDeptRoomWeekCalendarSummaryResult> wLst { get; set; }
    }
}