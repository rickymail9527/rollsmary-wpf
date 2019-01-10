using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class GetTelebetTranInfoRp: LegacyResponseBaseModel {

        private GetTelebetTranInfoDataModel _wData = new GetTelebetTranInfoDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetTelebetTranInfoDataModel wData { get { return _wData; } set { _wData = value; } }

        public GetTelebetTranInfoRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class GetTelebetTranInfoDataModel {
        [JsonProperty(PropertyName = "ratio")]
        public decimal wRatio { get; set; }
        [JsonProperty(PropertyName = "realCapital")]
        public decimal wRealCapital { get; set; }

        [JsonProperty(PropertyName = "refNoList")]
        public List<GetTelebetTranInfo_RefNo_Model> wRefNoLst { get; set; }
    }
    public class GetTelebetTranInfo_RefNo_Model {
        [JsonProperty(PropertyName = "refNo")]
        public string wRefNo { get; set; }
    }
}