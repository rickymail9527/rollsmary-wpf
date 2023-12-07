using System;
using RollsMary.Share.Models;
namespace RollsMary.TeleBet.Model {
    public class MTBPointToAdmissionModel : ModelBase {
        public long TelebetTranDtlRowID { get; set; }
        public string AgentCodeIn { get; set; }
        public decimal AmountCash { get; set; }
        public decimal AmountMarker { get; set; }
        public decimal Amount { get; set; }
        public decimal ActualAmount { get; set; }
        public decimal AvailCredit { get; set; }
        public decimal Ratio { get; set; }
        public string CurrCode { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public string CustCName { get; set; }
    }
}
