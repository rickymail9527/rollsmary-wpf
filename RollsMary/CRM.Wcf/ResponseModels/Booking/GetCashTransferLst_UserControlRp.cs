using CRM.Data.DataContext.BookingDataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetCashTransferLst_UserControlRp : BaseListRp {
        [DataMember]
        public List<GetCashTransferLst_UserControlResult> wLst { get; set; }
    }
}