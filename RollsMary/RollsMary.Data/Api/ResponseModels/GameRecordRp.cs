using Newtonsoft.Json;
using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;

namespace RollsMary.Data.Api.ResponseModels {
    public class GameRecordRp: CallApiRpMsg {
        [JsonProperty(PropertyName = "totalCount")]
        public int totalCount { get; set; }

        private List<GameRecordModel> _gameRecords = new List<GameRecordModel>();
        [JsonProperty(PropertyName = "gameRecords")]
        public List<GameRecordModel> gameRecords { get { return _gameRecords; } set { _gameRecords = value; } }
    }

    public class GameRecordModel {

        [JsonProperty(PropertyName = "tranDate")]
        public DateTime tranDate { get; set; }

        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }

        [JsonProperty(PropertyName = "transactionTypeCd")]
        public string transactionTypeCd { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal winLoss { get; set; }

        [JsonProperty(PropertyName = "balanceChange")]
        public decimal balanceChange { get; set; }

        [JsonProperty(PropertyName = "tableBalance")]
        public decimal tableBalance { get; set; }

    }
}
