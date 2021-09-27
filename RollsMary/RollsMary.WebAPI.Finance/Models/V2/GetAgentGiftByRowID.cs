using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetAgentGiftByRowIDRt : BaseRt {

        [JsonProperty(PropertyName = "RowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "RecType")]
        public String RecType { get; set; }


    }


    public class GetAgentGiftByRowIDApiRt : BaseReq {

        [JsonProperty(PropertyName = "RowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "RecType")]
        public String RecType { get; set; }


    }


    public class GetAgentGiftByRowIDRp : BaseReponseModel {
        private List<GetAgentGiftByRowIDModel> _Lst = new List<GetAgentGiftByRowIDModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentGiftByRowIDModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetAgentGiftByRowIDModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentDisplay")]
        public string AgentDisplay { get; set; }

        [JsonProperty(PropertyName = "bookingType")]
        public string BookingType { get; set; }

        [JsonProperty(PropertyName = "bookingTitle")]
        public string BookingTitle { get; set; }

        [JsonProperty(PropertyName = "bookingDateTime")]
        public DateTime BookingDateTime { get; set; }

        [JsonProperty(PropertyName = "bookingDetail")]
        public string BookingDetail { get; set; }
    }

    public class GetAgentGiftByRowIDResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentGiftByRowIDModel> Result { get; set; }
    }


}