using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SetPitGamingInfoRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SetPitGamingInfoModel> pDataList { get; set; }
    }

    public class SetPitGamingInfoModel {
        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "recType")]
        public string RecType { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal Amount { get; set; }

    }
}