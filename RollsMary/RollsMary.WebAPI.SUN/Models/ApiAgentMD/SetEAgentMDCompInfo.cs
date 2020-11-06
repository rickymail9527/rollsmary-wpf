using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [Serializable]
    [XmlRoot("Record")]
    [JsonObject]
    [Validator(typeof(SetEAgentMDCompInfoValidator))]
    public class SetEAgentMDCompInfo {
        [XmlAttribute]
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [XmlAttribute]
        [JsonProperty("workInfo")]
        public string WorkInfo { get; set; }
        [XmlAttribute]
        [JsonProperty("position")]
        public string Position { get; set; }
        [XmlAttribute]
        [JsonProperty("compName")]
        public string CompName { get; set; }
        [XmlAttribute]
        [JsonProperty("isListed")]
        public string IsListed { get; set; }
        [XmlAttribute]
        [JsonProperty("listedNo")]
        public string ListedNo { get; set; }
        [XmlAttribute]
        [JsonProperty("compNationality")]
        public string CompNationality { get; set; }
        [XmlAttribute]
        [JsonProperty("compScale")]
        public string CompScale { get; set; }
        [XmlAttribute]
        [JsonProperty("establishment")]
        public string Establishment { get; set; }
        [XmlAttribute]
        [JsonProperty("compType")]
        public string CompType { get; set; }
        [XmlAttribute]
        [JsonProperty("compAsset")]
        public string CompAsset { get; set; }
        [XmlAttribute]
        [JsonProperty("hasAssetCert")]
        public string HasAssetCert { get; set; }
        [XmlAttribute]
        [JsonProperty("nationality")]
        public string Nationality { get; set; }
        [XmlAttribute]
        [JsonProperty("provinceCode")]
        public string ProvinceCode { get; set; }
        [XmlAttribute]
        [JsonProperty("cityCode")]
        public string CityCode { get; set; }
        [XmlAttribute]
        [JsonProperty("countyCode")]
        public string CountyCode { get; set; }
        [XmlAttribute]
        [JsonProperty("streetCode")]
        public string StreetAddr { get; set; }
        [XmlAttribute]
        [JsonProperty("house")]
        public string HouseAddr { get; set; }
        [XmlAttribute]
        [JsonProperty("building")]
        public string BuildingAddr { get; set; }
        [XmlAttribute]
        [JsonProperty("floor")]
        public string FloorAddr { get; set; }
        [XmlAttribute]
        [JsonProperty("block")]
        public string BlockAddr { get; set; }
        [XmlAttribute]
        [JsonProperty("postCode")]
        public string PostCode { get; set; }
        [XmlAttribute]
        [JsonProperty("businessType")]
        public string BusinessType { get; set; }
        [XmlAttribute]
        [JsonProperty("businessCategory")]
        public string BusinessCategory { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string CountryCode { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string DialCode { get; set; }
        [XmlIgnore]
        [JsonProperty("countryDialCode")]
        public string CountryDialCode { get; set; }
        [XmlAttribute]
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [XmlAttribute]
        [JsonIgnore]
        public string RecStatus = "A";
        [XmlAttribute]
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [XmlAttribute]
        [JsonProperty("registeredFund")]
        public string RegisteredFund { get; set; }
        [XmlIgnore]
        [JsonProperty("eAgentMDTelList")]
        public SetEAgentMDCompTel[] AgentMDTelList { get; set; }
        [XmlAttribute]
        [JsonProperty("recordStatus")]
        public RecordStatus RecordState { get; set; }
    }
}