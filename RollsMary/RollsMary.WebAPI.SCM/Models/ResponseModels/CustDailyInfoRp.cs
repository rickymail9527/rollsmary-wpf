using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Models;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class CustDailyInfoRp : LegacyResponseBaseModel {

        [JsonProperty(PropertyName = "dataList")]
        public List<SCM_GetTelebetTranInfo_EasyBetResult> wLst { get; set; }

        public CustDailyInfoRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }
}