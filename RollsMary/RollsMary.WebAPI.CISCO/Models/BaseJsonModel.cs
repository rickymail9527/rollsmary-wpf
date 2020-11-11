using System;

namespace RollsMary.WebAPI.CISCO.Models {
    public class BaseJsonModel {
        public int TestMode { get; set; }
        public string NonceToken { get; set; }
        public DateTime LastUpdDT { get; set; }
    }
}