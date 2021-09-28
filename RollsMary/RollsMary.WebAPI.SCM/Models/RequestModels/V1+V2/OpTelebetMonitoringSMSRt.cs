using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class OpTelebetMonitoringSMSRt {
        /* 傳參數ParamIn
            sessionID : 111111
            tableNo : "2301"
            seatID : 12
        */

        [JsonProperty(PropertyName = "sessionID")]
        public long pSessionID { get; set; }

        [JsonProperty(PropertyName = "tableNo")]
        public string pTableNo { get; set; }

        [JsonProperty(PropertyName = "seatID")]
        public int pSeatID { get; set; }
    }
}