using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetDeptResponseRoomRt : BaseRt {
        [DataMember]
        public List<SetDeptResponseRoomResult> pDeptRespRoomLst { get; set; }

        [DataMember]
        public char pReturnResult { get; set; }
    }
}
