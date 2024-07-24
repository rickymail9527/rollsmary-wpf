using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingGolfCourseByBookingRidResult {
        //擴展這個 用於將日期裝換成string類型 解決時區問題
        
        [DataMember]
        public string wTeeOffDateTime { get; set; }

        [DataMember]
        public string wApplyDateTime { get; set; }

    }
}
