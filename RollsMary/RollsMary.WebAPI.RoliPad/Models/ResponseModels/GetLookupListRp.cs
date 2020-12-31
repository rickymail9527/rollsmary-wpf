using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class GetLookupListRp : WsMsg {

        [JsonProperty(PropertyName = "mLookupLst")]
        public List<RoliPad_GetLookupListResult> wLst { get; set; }

        public GetLookupListRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.wLst = new List<RoliPad_GetLookupListResult>();
        }
    }
}