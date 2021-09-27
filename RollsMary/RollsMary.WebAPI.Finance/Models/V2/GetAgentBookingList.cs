using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class FinAppGetAgentBookingListRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "isNew")]
        public string IsNew { get; set; }

        [JsonProperty(PropertyName = "recordFm")]
        public int RecordFm { get; set; }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }
    }

    public class FinAppGetAgentBookingListApiRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "isNew")]
        public string IsNew { get; set; }

        [JsonProperty(PropertyName = "recordFm")]
        public int RecordFm { get; set; }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }
    }

    public class GetAgentBookingListRp : BaseReponseModel {
        private List<GetAgentBookingListModel> _Lst = new List<GetAgentBookingListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentBookingListModel> Lst { get { return _Lst; } set { _Lst = value; } }

        [JsonProperty(PropertyName = "recordCount")]
        public int RecordCount { get; set; }

        [JsonProperty(PropertyName = "totalCount")]
        public int TotalCount { get; set; }
    }

    public class GetAgentBookingListModel {
        [JsonProperty(PropertyName = "rowNum")]
        public long RowNum { get; set; }

        

        [JsonProperty(PropertyName = "bookingType")]
        public string BookingType { get; set; }

        [JsonProperty(PropertyName = "recTitle")]
        public string RecTitle { get; set; }

        [JsonProperty(PropertyName = "bookingCount")]
        public int BookingCount { get; set; }

        [JsonProperty(PropertyName = "bookingDateTime")]
        public DateTime BookingDateTime { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "recContent")]
        public string RecContent { get; set; }

        [JsonProperty(PropertyName = "startPointStr")]
        public string StartPointStr { get; set; }

        [JsonProperty(PropertyName = "endPointStr")]
        public string EndPointStr { get; set; }

        [JsonProperty(PropertyName = "footerIconLink")]
        public string FooterIconLink { get; set; }

        [JsonProperty(PropertyName = "recFooter")]
        public string RecFooter { get; set; }


    }

    public class GetAgentBookingListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentBookingListModel> Result { get; set; }
    }
}