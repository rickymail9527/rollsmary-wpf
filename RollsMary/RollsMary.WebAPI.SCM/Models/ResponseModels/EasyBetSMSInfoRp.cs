using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class EasyBetSMSInfoRp : WebApiRpMsg {

        [JsonProperty(PropertyName = "dataList")]
        public List<GetEasyBetDailySMSInfoResult> wLst { get; set; }

        public EasyBetSMSInfoRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }
}