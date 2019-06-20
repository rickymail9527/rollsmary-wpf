using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 17. Get Agent Profile Location List  地區列表
    /// </summary>
    public class GetAgentProfileLocationListRp : ResponseBaseModel {
        private List<GetAgentProfileLocationListDataModel> _data = new List<GetAgentProfileLocationListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileLocationListDataModel> Data { get { return _data; } set { _data = value; } }

    }

    public class GetAgentProfileLocationListDataModel {
        [JsonProperty(PropertyName = "locationGrp")]
        public string LocationGrp { set; get; }

        [JsonProperty(PropertyName = "locationGrpName")]
        public string LocationGrpName { get; set; }

    }
}