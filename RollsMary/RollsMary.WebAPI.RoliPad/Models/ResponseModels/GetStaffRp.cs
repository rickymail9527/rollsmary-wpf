using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class GetStaffRp : WsMsg {

        private StaffInfoModel _wData = new StaffInfoModel();
        [JsonProperty(PropertyName = "Staff")]
        public StaffInfoModel staff { get { return _wData; } set { _wData = value; } }

        public GetStaffRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.staff.wUsrRid = 0;
            this.staff.wLoginName = "";
            this.staff.wDisplayName = "";
            this.staff.wTitle = "";
            this.staff.wSessionToken = "";
            this.staff.wCompNo = 0;
            this.staff.wLineGrp = "";
            this.staff.wCageCodeIn = "";
            this.staff.wRoleCd = "";
            this.staff.wActionCode = "";
            this.staff.wLineGrpCompCName = "";
            this.staff.wCurrCode = "";
        }

        public class StaffInfoModel {
            [JsonProperty(PropertyName = "wUsrRid")]
            public long wUsrRid { get; set; }

            [JsonProperty(PropertyName = "wLoginName")]
            public string wLoginName { get; set; }

            [JsonProperty(PropertyName = "wDisplayName")]
            public string wDisplayName { get; set; }

            [JsonProperty(PropertyName = "wTitle")]
            public string wTitle { get; set; }

            [JsonProperty(PropertyName = "wSessionToken")]
            public string wSessionToken { get; set; }

            [JsonProperty(PropertyName = "wCompNo")]
            public int wCompNo { get; set; }

            [JsonProperty(PropertyName = "wLineGrp")]
            public string wLineGrp { get; set; }

            [JsonProperty(PropertyName = "wCageCodeIn")]
            public string wCageCodeIn { get; set; }

            [JsonProperty(PropertyName = "wRoleCd")]
            public string wRoleCd { get; set; }

            [JsonProperty(PropertyName = "wActionCode")]
            public string wActionCode { get; set; }

            [JsonProperty(PropertyName = "wLineGrpCompCName")]
            public string wLineGrpCompCName { get; set; }

            [JsonProperty(PropertyName = "wCurrCode")]
            public string wCurrCode { get; set; }
        }
    }
}