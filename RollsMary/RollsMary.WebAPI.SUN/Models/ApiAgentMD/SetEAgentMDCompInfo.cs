using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDCompInfoValidator))]
    public class SetEAgentMDCompInfo
    {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("workInfo")]
        public string wWorkInfo { get; set; }
		[XmlAttribute]
        [JsonProperty("position")]
        public string wPosition { get; set; }
		[XmlAttribute]
        [JsonProperty("compName")]
        public string wCompName { get; set; }
		[XmlAttribute]
        [JsonProperty("isListed")]
        public string wIsListed { get; set; }
		[XmlAttribute]
        [JsonProperty("listedNo")]
        public string wListedNo { get; set; }
		[XmlAttribute]
        [JsonProperty("compNationality")]
        public string wCompNationality { get; set; }
        [XmlAttribute]
        [JsonProperty("compScale")]
        public string wCompScale { get; set; }
		[XmlAttribute]
        [JsonProperty("establishment")]
        public string wEstablishment { get; set; }
		[XmlAttribute]
        [JsonProperty("compType")]
        public string wCompType { get; set; }
		[XmlAttribute]
        [JsonProperty("compAsset")]
        public string wCompAsset { get; set; }
		[XmlAttribute]
        [JsonProperty("hasAssetCert")]
        public string wHasAssetCert { get; set; }
		[XmlAttribute]
        [JsonProperty("nationality")]
        public string wNationality { get; set; }
        [XmlAttribute]
        [JsonProperty("provinceCode")]
        public string wProvinceCode { get; set; }
        [XmlAttribute]
        [JsonProperty("cityCode")]
        public string wCityCode { get; set; }
        [XmlAttribute]
        [JsonProperty("countyCode")]
        public string wCountyCode { get; set; }
        [XmlAttribute]
        [JsonProperty("streetCode")]
        public string wStreetCode { get; set; }
        [XmlAttribute]
        [JsonProperty("house")]
        public string wHouse { get; set; }
        [XmlAttribute]
        [JsonProperty("building")]
        public string wBuilding { get; set; }
		[XmlAttribute]
        [JsonProperty("floor")]
        public string wFloor { get; set; }
        [XmlAttribute]
        [JsonProperty("block")]
        public string wBlock { get; set; }
		[XmlAttribute]
        [JsonProperty("postCode")]
        public string wPostCode { get; set; }
		[XmlAttribute]
        [JsonProperty("businessType")]
        public string wBusinessType { get; set; }
        [XmlAttribute]
        [JsonProperty("businessCategory")]
        public string wBusinessCategory { get; set; }
		[XmlAttribute]
        [JsonProperty("updBy")]
        public long wUpdBy { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public DateTime wUpdDt = DateTime.Now;
        [XmlAttribute]
        [JsonIgnore]
        public string wCountryCode { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string wDialCode { get; set; }
        [XmlIgnore]
        [JsonProperty("countryDialCode")]
        public string CountryDialCode { get; set; }
        [XmlAttribute]
        [JsonProperty("tel")]
        public string wTel { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string wStatus = "A";
        [XmlAttribute]
        [JsonProperty("remark")]
        public string wRemark { get; set; }
        [XmlAttribute]
        [JsonProperty("registeredFund")]
        public string wRegisteredFund { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus RecordState { get; set; }
    }
}