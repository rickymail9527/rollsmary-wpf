using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class FinanceAppQRCodeModel {
        public string serviceNo { get; set; }
        public string serviceTitle { get; set; }
        public int? companyNo { get; set; }
        public string companyName { get; set; }
        public int? reservationType { get; set; }
        public DateTime? reservationTime { get; set; }
        public DateTime? expiredAt { get; set; }

        private List<FinanceAppQRCodeDtlModel> _DataLst = new List<FinanceAppQRCodeDtlModel>();
        public List<FinanceAppQRCodeDtlModel> services { get { return _DataLst; } set { _DataLst = value; } }

    }
    
}