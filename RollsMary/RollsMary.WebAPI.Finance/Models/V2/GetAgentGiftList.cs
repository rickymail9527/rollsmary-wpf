using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class FinAppGetAgentGiftListRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "curDateTime")]
        public DateTime CurDateTime { get; set; }

        [JsonProperty(PropertyName = "isNew")]
        public string IsNew { get; set; }

        [JsonProperty(PropertyName = "recordFm")]
        public int RecordFm { get; set; }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }
    }


    public class FinAppGetAgentGiftListApiRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "curDateTime")]
        public DateTime CurDateTime { get; set; }

        [JsonProperty(PropertyName = "isNew")]
        public string IsNew { get; set; }

        [JsonProperty(PropertyName = "recordFm")]
        public int RecordFm { get; set; }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }
    }



    public class GetAgentGiftListRp : BaseReponseModel {
        private List<GetAgentGiftListModel> _Lst = new List<GetAgentGiftListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentGiftListModel> Lst { get { return _Lst; } set { _Lst = value; } }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }

        [JsonProperty(PropertyName = "totalCount")]
        public int TotalCount { get; set; }
    }

    public class GetAgentGiftListModel {
        [JsonProperty(PropertyName = "rowNum")]
        public long RowNum { get; set; }

        [JsonProperty(PropertyName = "bookingRid")]
        public long BookingRid { get; set; }

        [JsonProperty(PropertyName = "bookingType")]
        public string BookingType { get; set; }

        [JsonProperty(PropertyName = "recTitle")]
        public string RecTitle { get; set; }

        [JsonProperty(PropertyName = "recDateTime")]
        public DateTime RecDateTime { get; set; }
    }

    public class GetAgentGiftListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentGiftListModel> Result { get; set; }
    }
}