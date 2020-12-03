using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    [Serializable]
    [JsonObject]
    [Validator(typeof(SetNonStandardLossNoticeValidator))]
    public class SetNonStandardLossNotice {
        [JsonProperty("rowID")]
        public long RowID { get; set; }

        [JsonProperty("compNo")]
        public int CompNo { get; set; }

        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty("title")]
        public string Title { get; set; }

        [JsonProperty("reason")]
        public string Reason { get; set; }

        [JsonProperty("recType")]
        public string RecType { get; set; }

        [JsonProperty("recDate")]
        public string RecDate { get; set; }

        [JsonProperty("recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty("crtBy")]
        public long CrtBy { get; set; }

        private RecordStatus _recordStatus;

        [JsonProperty("recordStatus")]
        public RecordStatus RecordStatus { get { return _recordStatus; } set { _recordStatus = value; RecordState = (char)value; } }

        [JsonProperty("recordState")]
        public char RecordState { get; private set; }

        [JsonProperty("isSubmitted")]
        public bool IsSubmitted { get; set; }
    }
}