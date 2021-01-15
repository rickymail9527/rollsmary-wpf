using System;

namespace RollsMary.Share.Models {

    public class SUNAppQRCodeModel {
        public string serviceNo { get; set; }
        public string serviceTitle { get; set; }
        public int? companyNo { get; set; }
        public string companyName { get; set; }
        public int? reservationType { get; set; }
        public DateTime? reservationTime { get; set; }
        public DateTime? expiredAt { get; set; }
        public SUNAppQRCodeDtlModel[] services { get; set; }

    }
    
}