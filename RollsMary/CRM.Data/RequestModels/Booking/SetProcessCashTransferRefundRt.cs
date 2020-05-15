using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetProcessCashTransferRefundRt : BaseRt {
        [DataMember]
        public List<SetProcessCashTransferRefund> pLst { get; set; }
    }

    public class SetProcessCashTransferRefund {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string wRefNo { get; set; }

        [DataMember]
        public long wRefRID { get; set; }

        [DataMember]
        public string wInAgentCodeIn { get; set; }

        [DataMember]
        public string wOutAgentCodeIn { get; set; }

        [DataMember]
        public string wCurrCode { get; set; }

        [DataMember]
        public decimal wAmount { get; set; }

        [DataMember]
        public string wType { get; set; }

        [DataMember]
        public string wRemark { get; set; }

        [DataMember]
        public char wStatus { get; set; }

        [DataMember]
        public string wTransferGUID { get; set; }

        [DataMember]
        public long wCrtBy { get; set; }

        [DataMember]
        public DateTime wCrtDt { get; set; }

        [DataMember]
        public long wUpdBy { get; set; }

        [DataMember]
        public DateTime wUpdDt { get; set; }

        [DataMember]
        public string RecordState { get; set; }

    }
}
