using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class ChangeZoneRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "fromZoneCd")]
        public string FromZoneCd { get; set; }

        [JsonProperty(PropertyName = "toZoneCd")]
        public string ToZoneCd { get; set; }

        [JsonProperty(PropertyName = "custCurTableBal")]
        public decimal CustCurTableBal { get; set; }
    }

    public class SetTelebetChageZoneModel {
        public long RowID { get; set; }

        public DateTime CrtTimestamp { get; set; }

        public long AdmissionID { get; set; }

        public string FromZoneCD { get; set; }

        public string ToZoneCD { get; set; }

        public decimal TableCheckOutAmt { get; set; }

        public string RecordState { get; set; }
    }

}