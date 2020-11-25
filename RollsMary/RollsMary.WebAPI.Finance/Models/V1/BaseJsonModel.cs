using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class BaseJsonModel {
        public int TestMode { get; set; }
        public string NonceToken { get; set; }
        public DateTime LastUpdDT { get; set; }
    }
}