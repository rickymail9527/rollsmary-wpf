using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentQRCodeRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "deviceId")]
        public string pDeviceId { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

    }

    public class GetAgentQRCodeRp {
        //[JsonProperty(PropertyName = "qrCode")]
        //public byte[] qrCode { get; set; }

        [JsonProperty(PropertyName = "qrCodeStr")]
        public string qrCodeStr { get; set; }


        [JsonProperty(PropertyName = "cardNo")]
        public string wCardNo { get; set; }

    }
}