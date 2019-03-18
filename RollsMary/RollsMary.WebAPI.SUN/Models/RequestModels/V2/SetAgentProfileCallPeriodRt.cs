using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 15. Set Agent Profile Call Period 接收電話時段
    /// </summary>
    public class SetAgentProfileCallPeriodRt {
        private List<SetAgentProfileCallPeriodDataMode> _data = new List<SetAgentProfileCallPeriodDataMode>();
        [JsonProperty(PropertyName = "data")]
        public List<SetAgentProfileCallPeriodDataMode> Data { get { return _data; } set { _data = value; } }
    }

    public class SetAgentProfileCallPeriodDataMode {
        [JsonProperty(PropertyName = "agentProfileCallPeriodRID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "telStatus")]
        public char TelStatus { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "usrSMSTelRID")]
        public long UsrSMSTelRID { get; set; }

        [JsonProperty(PropertyName = "weekDayList")]
        public string WeekDayList { get; set; }

        [JsonProperty(PropertyName = "startTime")]
        public TimeSpan StartTime { get; set; }

        [JsonProperty(PropertyName = "endTime")]
        public TimeSpan EndTime { get; set; }

    }
}