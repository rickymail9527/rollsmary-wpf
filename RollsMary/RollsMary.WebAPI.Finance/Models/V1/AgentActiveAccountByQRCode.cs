using System;
using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class AgentActiveAccountByQRCodeRt {
        [JsonProperty(PropertyName = "qrCodeStr")]
        public string pQRCodeStr { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string pDeviceName { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string pDeviceType { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class QRCodeContentDataForActiveAgentModel {
       
        public string pAgentCodeIn { get; set; }
        public string pDialCode { get; set; }
        public string pTel { get; set; }
        public string pExpireTimeStr { get; set; }

    }



    public class AgentActiveAccountByQRCodeRp {
  
    }
}