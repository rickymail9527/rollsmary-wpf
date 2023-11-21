using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class EasyBetGameInfoRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<GetEasyBetGameInfoDataModel> pDataList { get; set; }

    }

    public class GetEasyBetGameInfoDataModel {
        [JsonProperty(PropertyName = "zoneCD")]
        public string wZoneCD { get; set; }

        [JsonProperty(PropertyName = "sessionID")]
        public long wSessionID { get; set; }

        [JsonProperty(PropertyName = "checkOutDateTime")]
        public DateTime wCheckOutDateTime { get; set; }

    }
}