using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.RoliPad.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.RoliPad.Models.ResponseModels {
    public class AgentDtlRp : WsMsg {

        private AgentInfoModel _wData = new AgentInfoModel();
        [JsonProperty(PropertyName = "AgentDtl")]
        public AgentInfoModel Agent { get { return _wData; } set { _wData = value; } }

        public AgentDtlRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            this.Agent.wUsrRid = 0;
            this.Agent.wCompNo = 0;
            this.Agent.wGroupNo = "";
            this.Agent.wAgentNo = "";
            this.Agent.wAgentCode = "";
            this.Agent.wCName = "";
            this.Agent.wEName = "";
            this.Agent.wUpLvlAgentCodeIn = "";
            this.Agent.wAgentCodeDisplay = "";

            this.Agent.wAddress = "";
            this.Agent.wProvince = "";
            this.Agent.wCity = "";
            this.Agent.wNationality = "";
            this.Agent.wPostalCode = "";
            this.Agent.wCounty = "";

            this.Agent.wOccupation = "";
            this.Agent.wPost = "";
            this.Agent.wAssetsReport = "";
            this.Agent.wAgentCreateAmt = "";

            this.Agent.wIsNameCardProvided = "";
            this.Agent.wIsBindingMobileSunApps = "";
            this.Agent.wExpAutoTransfer = "";

            this.Agent.wRelation = "";
            this.Agent.wRelativeName = "";
            this.Agent.wRelativeDepartment = "";

            this.Agent.wTelebetCurrCode = "";

            this.Agent.wEmail = "";
            this.Agent.wSMS_Remark = "";
            this.Agent.wQQ = "";
            this.Agent.wWeChat = "";
            this.Agent.wWhatsapp = "";
            this.Agent.wLine = "";
            this.Agent.wOtherSocialMedia = "";

            this.Agent.wOverseasVIPExp = "";
            this.Agent.wOverseasVIPExpDtl = "";
            this.Agent.wOverseasTimes = "";
            this.Agent.wOverseasArea = "";
            this.Agent.wOverseasFrequency = "";

            this.Agent.wOtherCageCredit = "";
            this.Agent.wOtherCage = "";
            this.Agent.wOtherCageType = "";

            this.Agent.wPlaceOfIssue = "";
            this.Agent.wIsQueProvided = "";
        }

        public class AgentInfoModel {
            [JsonProperty(PropertyName = "wUsrRid")]
            public long wUsrRid { get; set; }

            [JsonProperty(PropertyName = "wCompNo")]
            public int wCompNo { get; set; }

            [JsonProperty(PropertyName = "wGroupNo")]
            public string wGroupNo { get; set; }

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



            [JsonProperty(PropertyName = "wAddress")]
            public string wAddress { get; set; }

            [JsonProperty(PropertyName = "wProvince")]
            public string wProvince { get; set; }

            [JsonProperty(PropertyName = "wCity")]
            public string wCity { get; set; }

            [JsonProperty(PropertyName = "wNationality")]
            public string wNationality { get; set; }

            [JsonProperty(PropertyName = "wPostalCode")]
            public string wPostalCode { get; set; }

            [JsonProperty(PropertyName = "wCounty")]
            public string wCounty { get; set; }



            [JsonProperty(PropertyName = "wOccupation")]
            public string wOccupation { get; set; }

            [JsonProperty(PropertyName = "wPost")]
            public string wPost { get; set; }

            [JsonProperty(PropertyName = "wAssetsReport")]
            public string wAssetsReport { get; set; }

            [JsonProperty(PropertyName = "wAgentCreateAmt")]
            public string wAgentCreateAmt { get; set; }



            [JsonProperty(PropertyName = "wIsNameCardProvided")]
            public string wIsNameCardProvided { get; set; }

            [JsonProperty(PropertyName = "wIsBindingMobileSunApps")]
            public string wIsBindingMobileSunApps { get; set; }

            [JsonProperty(PropertyName = "wExpAutoTransfer")]
            public string wExpAutoTransfer { get; set; }



            [JsonProperty(PropertyName = "wRelation")]
            public string wRelation { get; set; }

            [JsonProperty(PropertyName = "wRelativeName")]
            public string wRelativeName { get; set; }

            [JsonProperty(PropertyName = "wRelativeDepartment")]
            public string wRelativeDepartment { get; set; }



            [JsonProperty(PropertyName = "wTelebetCurrCode")]
            public string wTelebetCurrCode { get; set; }



            [JsonProperty(PropertyName = "wEmail")]
            public string wEmail { get; set; }

            [JsonProperty(PropertyName = "wSMS_Remark")]
            public string wSMS_Remark { get; set; }

            [JsonProperty(PropertyName = "wQQ")]
            public string wQQ { get; set; }

            [JsonProperty(PropertyName = "wWeChat")]
            public string wWeChat { get; set; }

            [JsonProperty(PropertyName = "wWhatsapp")]
            public string wWhatsapp { get; set; }

            [JsonProperty(PropertyName = "wLine")]
            public string wLine { get; set; }

            [JsonProperty(PropertyName = "wOtherSocialMedia")]
            public string wOtherSocialMedia { get; set; }



            [JsonProperty(PropertyName = "wOverseasVIPExp")]
            public string wOverseasVIPExp { get; set; }

            [JsonProperty(PropertyName = "wOverseasVIPExpDtl")]
            public string wOverseasVIPExpDtl { get; set; }

            [JsonProperty(PropertyName = "wOverseasTimes")]
            public string wOverseasTimes { get; set; }

            [JsonProperty(PropertyName = "wOverseasArea")]
            public string wOverseasArea { get; set; }

            [JsonProperty(PropertyName = "wOverseasFrequency")]
            public string wOverseasFrequency { get; set; }



            [JsonProperty(PropertyName = "wOtherCageCredit")]
            public string wOtherCageCredit { get; set; }

            [JsonProperty(PropertyName = "wOtherCage")]
            public string wOtherCage { get; set; }

            [JsonProperty(PropertyName = "wOtherCageType")]
            public string wOtherCageType { get; set; }



            [JsonProperty(PropertyName = "wPlaceOfIssue")]
            public string wPlaceOfIssue { get; set; }

            [JsonProperty(PropertyName = "wIsQueProvided")]
            public string wIsQueProvided { get; set; }
        }
    }
}