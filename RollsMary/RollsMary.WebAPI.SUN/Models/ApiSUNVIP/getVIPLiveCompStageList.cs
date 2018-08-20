using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    public class getVIPLiveCompStageListRt {
        [JsonProperty(PropertyName = "UsrId")]
        public long pUsrId { get; set; }

    }

    public class getVIPLiveCompStageListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<VIPLiveCompStageDataModel> wResult { get; set; }
    }

    public class VIPLiveCompStageDataModel {
        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string wCompName { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "locationName")]
        public string wLocationName { get; set; }

        [JsonProperty(PropertyName = "region")]
        public string wRegion { get; set; }

        [JsonProperty(PropertyName = "regionName")]
        public string wRegionName { get; set; }

        [JsonProperty(PropertyName = "countByPerson")]
        public int wCountByPerson { get; set; }

        [JsonProperty(PropertyName = "countByTeam")]
        public int wCountByTeam { get; set; }

        [JsonProperty(PropertyName = "onDutyVipStaff")]
        public List<OnDutyVipStaffDataModel> OnDutyVipStaff { get; set; }


    }

    public class OnDutyVipStaffDataModel {
        [JsonProperty(PropertyName = "staffEName")]
        public string wStaffEName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }
    }



}