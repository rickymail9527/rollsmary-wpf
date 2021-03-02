using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class GetForgotPasswordRt {

        [JsonProperty(PropertyName = "areaCode")]
        public int AreaCode { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public int PhoneNo { get; set; }

        [JsonProperty(PropertyName = "agentId")]
        public long? AgentId { get; set; }

        [JsonProperty(PropertyName = "authId")]
        public long? AuthId { get; set; }
    }
}
