using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetCashTransferRefundRt : BaseRt {
        [DataMember]
        public List<GetCashTransferRefund_RefNoResult> pLst { get; set; }



    }
}
