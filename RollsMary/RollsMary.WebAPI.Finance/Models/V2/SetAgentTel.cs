using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetAgentTelRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SetAgentTelData> pDataList { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class SetAgentTelData {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "seq")]
        public int Seq { get; set; }

        [JsonProperty(PropertyName = "countryCode")]
        public string CountryCode { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "sunBinding")]
        public char SunBinding { get; set; }
    }

    public class SetAgentTelRp {
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }
    }

    public class SetUpdateTelList {
        public List<SetAgentTelModel> data { get; set; }
    }

    public class SetAgentTelModel {
        public string AgentCodeIn { get; set; }

        public int Seq { get; set; }

        public string CountryCode { get; set; }

        public string DialCode { get; set; }

        public string Tel { get; set; }

        public char SunBinding { get; set; }

        public long? UpdBy { get; set; }

    }

}