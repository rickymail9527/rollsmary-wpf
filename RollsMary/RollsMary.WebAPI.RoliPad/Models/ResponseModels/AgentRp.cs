using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class AgentRp : WsMsg {

        private AgentInfoModel _wData = new AgentInfoModel();
        [JsonProperty(PropertyName = "Staff")]
        public AgentInfoModel Agent { get { return _wData; } set { _wData = value; } }

        public AgentRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.Agent.wUsrRid = 0;
            this.Agent.wCompNo = 0;
            this.Agent.wGroupNo = "";
            this.Agent.wShareGrp = "";
            this.Agent.wAgentNo = "";
            this.Agent.wAgentCode = "";
            this.Agent.wCName = "";
            this.Agent.wEName = "";
            this.Agent.wUpLvlAgentCodeIn = "";
            this.Agent.wAgentCodeDisplay = "";
            this.Agent.wAgentPhone = "";
            this.Agent.wAuthIdentity = "";
            this.Agent.wLineGrp = "";
            this.Agent.wIsNewFormatLineGrp_V = false;
        }

        public class AgentInfoModel {
            [JsonProperty(PropertyName = "wUsrRid")]
            public long wUsrRid { get; set; }

            [JsonProperty(PropertyName = "wCompNo")]
            public int wCompNo { get; set; }

            [JsonProperty(PropertyName = "wGroupNo")]
            public string wGroupNo { get; set; }

            [JsonProperty(PropertyName = "wShareGrp")]
            public string wShareGrp { get; set; }

            [JsonProperty(PropertyName = "wAgentNo")]
            public string wAgentNo { get; set; }

            [JsonProperty(PropertyName = "wAgentCode")]
            public string wAgentCode { get; set; }

            [JsonProperty(PropertyName = "wAgentCode_Old")]
            public string wAgentCode_Old { get; set; }

            [JsonProperty(PropertyName = "wAgentCode_Src")]
            public string wAgentCode_Src { get; set; }

            [JsonProperty(PropertyName = "wCName")]
            public string wCName { get; set; }

            [JsonProperty(PropertyName = "wEName")]
            public string wEName { get; set; }

            [JsonProperty(PropertyName = "wUpLvlAgentCodeIn")]
            public string wUpLvlAgentCodeIn { get; set; }

            [JsonProperty(PropertyName = "wAgentCodeDisplay")]
            public string wAgentCodeDisplay { get; set; }

            [JsonProperty(PropertyName = "wAgentPhone")]
            public string wAgentPhone { get; set; }

            [JsonProperty(PropertyName = "wAgentCodeIn")]
            public string wAgentCodeIn { get; set; }

            [JsonProperty(PropertyName = "wType")]
            public string wType { get; set; }

            [JsonProperty(PropertyName = "wAuthIdentity")]
            public string wAuthIdentity { get; set; }

            [JsonProperty(PropertyName = "wAuthIdentityName")]
            public string wAuthIdentityName {
                get {
                    return (wType == "AGENT") ? Lang.txtAuthIndentityAgent : (wAuthIdentity == "AUTH") ? Lang.AuthIdentityAUTH : (wAuthIdentity == "BOSS") ? Lang.AuthIdentityBOSS : "";
                }
            }

            [JsonProperty(PropertyName = "wNickName")]
            public string wNickName { get; set; }

            [JsonProperty(PropertyName = "wNationality")]
            public string wNationality { get; set; }

            [JsonProperty(PropertyName = "wAddress")]
            public string wAddress { get; set; }

            [JsonProperty(PropertyName = "wTel")]
            public string wTel { get; set; }

            [JsonProperty(PropertyName = "wLineGrp")]
            public string wLineGrp { get; set; }

            [JsonProperty(PropertyName = "wAgentLevel")]
            public int wAgentLevel { get; set; }

            [JsonProperty(PropertyName = "wIsNewFormatLineGrp_V")]
            public bool wIsNewFormatLineGrp_V { get; set; }
        }
    }
}