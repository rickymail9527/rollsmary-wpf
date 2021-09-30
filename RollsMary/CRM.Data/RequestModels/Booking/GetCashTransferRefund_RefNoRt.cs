using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferRefund_RefNoRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

    }
}
