using RollsMary.Share.Models;

namespace RollsMary.Store.Model {

    public class CapitalModel : ModelBase {


        public decimal wHoldAmt { get; set; }

        public string wCurrCode { get; set; }

        public string wBPlayRefNo { get; set; }

        public long wCustomerRID { get; set; }

        public string wRemark { get; set; }




        public long wTmpSessionID { get; set; }

        public string wSessionIDStr { get; set; }

        public long wSessionID { get; set; }

        public long wTelebetRowID { get; set; }

        public long? wCustExternalRollRowID { get; set; }

        public long? wCustExternalRollDtlRowID { get; set; }

        public long wTelebetTranDtlRowID { get; set; }

        public string wTelbCustomerID { get; set; }


    }
}


