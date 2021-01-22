using System;

namespace RollsMary.Share.Models {

    public class UserEnquiryLogModel {
        public string wRecordType { get; set; }
        public string wComputerName { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wPage { get; set; }
        public string wPageName { get; set; }
        public string wAction { get; set; }
        public string wImgType { get; set; }
        public int wCompNo { get; set; }
        public long wUserRID { get; set; }
        public DateTime wDateTime { get; set; }
        public string wMacAddress { get; set; }
        public string wActionDesc { get; set; }
    }
}