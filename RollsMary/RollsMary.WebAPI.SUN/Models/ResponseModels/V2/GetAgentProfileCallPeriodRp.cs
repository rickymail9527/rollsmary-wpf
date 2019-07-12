using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 14. Get Agent Profile Call Period 接收電話時段
    /// </summary>
    public class GetAgentProfileCallPeriodRp : ResponseBaseModel {
        private List<GetAgentProfileCallPeriodDataModel> _data = new List<GetAgentProfileCallPeriodDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileCallPeriodDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileCallPeriodDataModel {
        [JsonProperty(PropertyName = "agentProfileCallPeriodRID")]
        public long AgentProfileCallPeriodRID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentName")]
        public string AuthAgentName { get; set; }

        [JsonProperty(PropertyName = "usrSMSTelRID")]
        public long UsrSMSTelRID { get; set; }

        [JsonProperty(PropertyName = "telStatus")]
        public char TelStatus { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "weekDayList")]
        public string WeekDayList { get; set; }

        [JsonProperty(PropertyName = "startTime")]
        public TimeSpan StartTime { get; set; }

        [JsonProperty(PropertyName = "endTime")]
        public TimeSpan EndTime { get; set; }
    }
}