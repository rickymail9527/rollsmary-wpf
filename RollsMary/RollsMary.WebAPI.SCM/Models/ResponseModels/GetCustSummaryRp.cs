using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class GetCustSummaryRp : LegacyResponseBaseModel {

        private GetCustSummaryDataModel _wData = new GetCustSummaryDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetCustSummaryDataModel wData { get { return _wData; } set { _wData = value; } }

        public GetCustSummaryRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class GetCustSummaryDataModel {
        [JsonProperty(PropertyName = "dataList")]
        public List<SCM_GetCustSummaryResult> wLst { get; set; }
    }
}