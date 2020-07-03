using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public class GetEAgentMDCompInfoRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("workInfo")]
        public string WorkInfo { get; set; }
        [JsonProperty("position")]
        public string Position { get; set; }
        [JsonProperty("compName")]
        public string CompName { get; set; }
        [JsonProperty("isListed")]
        public char IsListed { get; set; }
        [JsonProperty("listedNo")]
        public string ListedNo { get; set; }
        [JsonProperty("compNationality")]
        public string CompNationality { get; set; }
        [JsonProperty("compScale")]
        public string CompScale { get; set; }
        [JsonProperty("establishment")]
        public string Establishment { get; set; }
        [JsonProperty("compType")]
        public string CompType { get; set; }
        [JsonProperty("compAsset")]
        public string CompAsset { get; set; }
        [JsonProperty("hasAssetCert")]
        public char HasAssetCert { get; set; }
        [JsonProperty("nationality")]
        public string Nationality { get; set; }
        [JsonProperty("provinceCode")]
        public string ProvinceCode { get; set; }
        [JsonProperty("cityCode")]
        public string CityCode { get; set; }
        [JsonProperty("county")]
        public string CountyCode { get; set; }
        [JsonProperty("streetCode")]
        public string StreetAddr { get; set; }
        [JsonProperty("house")]
        public string HouseAddr { get; set; }
        [JsonProperty("building")]
        public string BuildingAddr { get; set; }
        [JsonProperty("floor")]
        public string FloorAddr { get; set; }
        [JsonProperty("block")]
        public string BlockAddr { get; set; }
        [JsonProperty("postCode")]
        public string PostCode { get; set; }
        [JsonProperty("nationalityName")]
        public string NationalityName { get; set; }
        [JsonProperty("provinceCName")]
        public string ProvinceCName { get; set; }
        [JsonProperty("cityCName")]
        public string CityCName { get; set; }
        [JsonProperty("countyCName")]
        public string CountyCName { get; set; }
        [JsonProperty("businessType")]
        public string BusinessType { get; set; }
        [JsonProperty("businessCategory")]
        public string BusinessCategory { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> UpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.Nullable<System.DateTime> UpdDt { get; set; }
        [JsonProperty("countryDialCode")]
        public string CountryDialCode { get; set; }
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [JsonProperty("status")]
        public System.Nullable<char> RecStatus { get; set; }
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [JsonProperty("registeredFund")]
        public decimal RegisteredFund { get; set; }
        [JsonProperty("updByCName")]
        public string UpdCName { get; set; }
        [JsonProperty("updByNickName")]
        public string UpdNickName { get; set; }
        [JsonProperty("eAgentMDTelList")]
        public List<GetEAgentMDCompTelRp> AgentMDTelList { get; set; }
    }
}