using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetRequestOrderListRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "teqAgentCodeIn")]
        public string ReqAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

    }

    public class GetRequestOrderListApiRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "teqAgentCodeIn")]
        public string ReqAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }
    }

    public class GetRequestOrderListRp : BaseReponseModel {
        private List<GetRequestOrderListModel> _Lst = new List<GetRequestOrderListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetRequestOrderListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetRequestOrderListModel {
        [JsonProperty(PropertyName = "bookingType")]
        public string BookingType { get; set; }

        [JsonProperty(PropertyName = "recTitle")]
        public string RecTitle { get; set; }

        [JsonProperty(PropertyName = "bookingCount")]
        public int BookingCount { get; set; }

        [JsonProperty(PropertyName = "bookingDT")]
        public DateTime BookingDT { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "recContent")]
        public string RecContent { get; set; }
    }

    public class GetRequestOrderListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetRequestOrderListModel> Result { get; set; }
    }

}



