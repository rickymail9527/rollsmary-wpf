using System;

namespace CRM.Share.Model {

    public class VoucherDetails {
        public long RowID { get; set; }

        public long? wVoucherRid { get; set; }

        public string wVoucherNo { get; set; }

        public string wVoucherType { get; set; }

        public decimal wAmount { get; set; }

        public string wServiceCounterName { get; set; }

        public long wServiceCounterRid { get; set; }

        public long wBookingRid { get; set; }

        public string wLineGrp { get; set; }

        public string wCurrCode { get; set; }

        public string wRemark { get; set; }

        public string wTicketType { get; set; }

        public int wSeqNo { get; set; }

        public string wStatus { get; set; }

        public DateTime wCrtDt { get; set; }

        public long wCrtBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public long wUpdBy { get; set; }
    }
}