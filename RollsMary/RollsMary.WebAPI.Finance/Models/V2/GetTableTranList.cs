using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTableTranListRt : BaseRt {
        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "sizeType")]
        public string pSizeType { get; set; }

    }

    public class GetTableTranListRp {
        private List<TableTranListModel> _DataLst = new List<TableTranListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<TableTranListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class TableTranListModel {

        [JsonProperty(PropertyName = "compCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "tableTranRID")]
        public string wTableCodeIn { get; set; }

        [JsonProperty(PropertyName = "roomCName")]
        public string wRoomCName { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wUsagedStatus { get; set; }

        [JsonProperty(PropertyName = "tableCName")]
        public string wTableCName { get; set; }

        [JsonProperty(PropertyName = "minAmt")]
        public decimal wMinAmt { get; set; }

        [JsonProperty(PropertyName = "imageKey")]
        public long wImageKey { get; set; }

        //[JsonProperty(PropertyName = "image")]
        //public System.Data.Linq.Binary FileData { get; set; }

        //[JsonProperty(PropertyName = "imageType")]
        //public string FileType { get; set; }

    }
}