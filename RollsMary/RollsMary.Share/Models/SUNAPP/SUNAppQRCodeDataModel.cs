using System;

namespace RollsMary.Share.Models {

    public class SUNAppQRCodeDataModel {
        public int Seq { get; set; }
        public string AgentCodeIn { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string CustName { get; set; }
        public string TranType { get; set; }
        public string CurrCode { get; set; }
        public decimal Amount { get; set; }
        public long UpdBy { get; set; }
        public string AppointmentCode { get; set; }

        public string RollType { get; set; }

        public string ShowType { get; set; }

    }
    
}