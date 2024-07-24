using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingGolfCourseResult {
        //解決時間轉換
        [DataMember]
        public string wApplyDt { get; set; }

        [DataMember]
        public string wTeeOffDt { get; set; }

    }
}
