using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRollingAndWinLossForThreeMonthRp : BaseRp {
        [DataMember]
        public List<GetRollingAndWinLossForThreeMonthResult> wLst { get; set; }
    }
}