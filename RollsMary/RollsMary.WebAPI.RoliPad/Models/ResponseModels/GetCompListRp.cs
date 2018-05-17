using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class GetCompListRp : WsMsg {

        [JsonProperty(PropertyName = "mCompanyList")]
        public List<RoliPad_GetCompListResult> wLst { get; set; }

        public GetCompListRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wLst = new List<RoliPad_GetCompListResult>();
        }
    }
}