using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTableSummaryRt : BaseRt {
        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLang { get; set; }

        [JsonProperty(PropertyName = "sizeType")]
        public string pSizeType { get; set; }

        public GetTableSummaryRt() {
            this.pCompNo = 0;
            this.pLocation = "";
            this.pLang = "zh-TW";
        }

    }

    public class GetTableSummaryRp {
        private List<TableSummaryModel> _DataLst = new List<TableSummaryModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<TableSummaryModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }



    public class TableSummaryModel {

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "currCodeAvailable")]
        public string wCurrCodeAvailable { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "cageCName")]
        public string wCageCName { get; set; }

        //[JsonProperty(PropertyName = "occupied")]
        //public int wOccupied { get; set; }

        //[JsonProperty(PropertyName = "booked")]
        //public int wBooked { get; set; }

        [JsonProperty(PropertyName = "available")]
        public int wAvailable { get; set; }

        [JsonProperty(PropertyName = "unavailable")]
        public int wUnAvailable { get; set; }

        [JsonProperty(PropertyName = "total")]
        public int wTotal { get; set; }

        [JsonProperty(PropertyName = "imageKey")]
        public long wImageKey { get; set; }

        //[JsonProperty(PropertyName = "image")]
        //public System.Data.Linq.Binary FileData { get; set; }

        //[JsonProperty(PropertyName = "imageType")]
        //public string FileType { get; set; }

        [JsonProperty(PropertyName = "address")]
        public string CageAddress { get; set; }

        [JsonProperty(PropertyName = "desc")]
        public string CageDesc { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime CageUpdDt { get; set; }



    }

}