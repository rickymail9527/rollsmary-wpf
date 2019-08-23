using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDCompInfoRp
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("workInfo")]
        public string wWorkInfo { get; set; }
        [JsonProperty("position")]
        public string wPosition { get; set; }
        [JsonProperty("compName")]
        public string wCompName { get; set; }
        [JsonProperty("isListed")]
        public char wIsListed { get; set; }
        [JsonProperty("listedNo")]
        public string wListedNo { get; set; }
        [JsonProperty("compNationality")]
        public string wCompNationality { get; set; }
        [JsonProperty("compScale")]
        public string wCompScale { get; set; }
        [JsonProperty("establishment")]
        public string wEstablishment { get; set; }
        [JsonProperty("compType")]
        public string wCompType { get; set; }
        [JsonProperty("compAsset")]
        public string wCompAsset { get; set; }
        [JsonProperty("hasAssetCert")]
        public char wHasAssetCert { get; set; }
        [JsonProperty("nationality")]
        public string wNationality { get; set; }
        [JsonProperty("provinceCode")]
        public string wProvinceCode { get; set; }
        [JsonProperty("cityCode")]
        public string wCityCode { get; set; }
        [JsonProperty("county")]
        public string wCountyCode { get; set; }
        [JsonProperty("streetCode")]
        public string wStreetCode { get; set; }
        [JsonProperty("house")]
        public string wHouse { get; set; }
        [JsonProperty("building")]
        public string wBuilding { get; set; }
        [JsonProperty("floor")]
        public string wFloor { get; set; }
        [JsonProperty("block")]
        public string wBlock { get; set; }
        [JsonProperty("postCode")]
        public string wPostCode { get; set; }
        [JsonProperty("nationalityName")]
        public string wNationalityName { get; set; }
        [JsonProperty("provinceCName")]
        public string wProvinceCName { get; set; }
        [JsonProperty("cityCName")]
        public string wCityCName { get; set; }
        [JsonProperty("countyCName")]
        public string wCountyCName { get; set; }
        [JsonProperty("businessType")]
        public string wBusinessType { get; set; }
        [JsonProperty("businessCategory")]
        public string wBusinessCategory { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> wUpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.Nullable<System.DateTime> wUpdDt { get; set; }
        [JsonProperty("countryDialCode")]
        public string CountryDialCode { get; set; }
        [JsonProperty("tel")]
        public string wTel { get; set; }
        [JsonProperty("status")]
        public System.Nullable<char> wStatus { get; set; }
        [JsonProperty("remark")]
        public string wRemark { get; set; }
        [JsonProperty("registeredFund")]
        public decimal wRegisteredFund { get; set; }
        [JsonProperty("updByCName")]
        public string UpdCName { get; set; }
        [JsonProperty("updByNickName")]
        public string UpdNickName { get; set; }
    }
}