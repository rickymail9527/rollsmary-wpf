using System;

namespace RollsMary.Data.RequestModels.IVR {
    public class BaseJsonModel {
        public int TestMode { get; set; }
        public string NonceToken { get; set; }
        public DateTime LastUpdDT { get; set; }
    }
}