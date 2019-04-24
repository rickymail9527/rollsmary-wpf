using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class OpTelebetMonitoringSMSRt {
        /* 傳參數ParamIn
            admissionId : 20010010
            tableNo : "2301"
            seatId : 12
        */

        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "tableNo")]
        public string TableNo { get; set; }

        [JsonProperty(PropertyName = "seatId")]
        public int SeatID { get; set; }
    }
}