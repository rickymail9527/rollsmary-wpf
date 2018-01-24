using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionCashTransferRt : BaseRt {
        [DataMember]
        public SetCashTransferResult pCashTransferResult { get; set; }

        [DataMember]
        public TransferModel pTransferModel { get; set; }

        [DataMember]
        public List<SetCashTransferDtlResult> pCashTransferDtlResult { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long? pAuthBy { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pRemark { get; set; }
    }
}
