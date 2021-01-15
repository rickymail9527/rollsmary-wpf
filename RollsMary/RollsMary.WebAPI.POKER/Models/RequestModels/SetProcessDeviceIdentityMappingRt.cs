using System;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class SetProcessDeviceIdentityMappingRt {
        public string IdentityType { get; set; }
        public string ReferTable { get; set; }
        public long? ReferRID { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string Model { get; set; }
        public string DeviceID { get; set; }
        public char? RecStatus { get; set; }
        public long? UpdBy { get; set; }
        public DateTime? UpdDt { get; set; }
        public long? CrtBy { get; set; }
        public DateTime? CrtTimestamp { get; set; }
    }
}
