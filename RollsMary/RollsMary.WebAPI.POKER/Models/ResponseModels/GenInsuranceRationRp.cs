using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class GenInsuranceRationRp : ResponseBaseModel {

        [JsonProperty(PropertyName = "insurance_ratio_list")]
        public List<InsuranceRatioItem> InsuranceRatioList { get; set; }
    }
}
