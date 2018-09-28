using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetCashTransferDtlRt : BaseRt {
        [DataMember]
        public List<SetCashTransferDtlResult> pLst { get; set; }

        [DataMember]
        public long? pCashTransferRid { get; set; }
    }
}
