using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentPointRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "yearMth")]
        public string pYearMth { get; set; }

       
    }

     public class GetAgentPointRp {
        private List<GetAgentPointModel> _Lst = new List<GetAgentPointModel>();

        [JsonProperty(PropertyName = "totExpInHKD")]
        public decimal? wTotalExpenseinHKD { get; set; }

        [JsonProperty(PropertyName = "totShareInHKD")]
        public decimal? wTotalSharePointinHKD { get; set; }

        [JsonProperty(PropertyName = "totNonShareInHKD")]
        public decimal? wTotalNonSharePointinHKD { get; set; }


        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentPointModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentPointModel {

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "shareNetPoint")]
        public decimal wShareNetPoint { get; set; }

        [JsonProperty(PropertyName = "sharePoint")]
        public decimal wSharePoint { get; set; }

        [JsonProperty(PropertyName = "subTotShareExp")]
        public decimal wSubTotShareExp { get; set; }

        [JsonProperty(PropertyName = "shareCurrentExp")]
        public decimal wShareCurrentExp { get; set; }

        [JsonProperty(PropertyName = "shareBFExp")]
        public decimal wShareBFExp { get; set; }

        [JsonProperty(PropertyName = "nonShareNetPoint")]
        public decimal wNonShareNetPoint { get; set; }

        [JsonProperty(PropertyName = "nonSharePoint")]
        public decimal wNonSharePoint { get; set; }

        [JsonProperty(PropertyName = "subTotNonShareExp")]
        public decimal wSubTotNonShareExp { get; set; }

        [JsonProperty(PropertyName = "nonShareCurrentExp")]
        public decimal wNonShareCurrentExp { get; set; }

        [JsonProperty(PropertyName = "nonShareBFExp")]
        public decimal wNonShareBFExp { get; set; }
    }
}