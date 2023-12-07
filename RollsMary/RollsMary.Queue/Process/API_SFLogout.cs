using Newtonsoft.Json;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSFLogout(string pDialCode, string pTel, string pAppType, ref int? pErrCode, ref string pErrMsg) {
            string _SFBOEndPoint = __info.GetSysTableValue_ByItemCode_SUNERP("SFBO_API_URL");
            AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                CountryDialingCd = pDialCode,
                PhoneNo = pTel,
                AppType = pAppType,
            };
            AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
            if (_chatRp != null && !string.IsNullOrEmpty(_chatRp.message)) {
                pErrCode = _chatRp.code;
                pErrMsg = _chatRp.message;
            }
        }

        public class AgentLogoutChatRt {
            [JsonProperty(PropertyName = "countryDialingCd")]
            public string CountryDialingCd { get; set; }

            [JsonProperty(PropertyName = "phoneNo")]
            public string PhoneNo { get; set; }

            [JsonProperty(PropertyName = "appType")]
            public string AppType { get; set; }
        }

        public class AgentLogoutChatRp {
            // For API error response
            [JsonProperty(PropertyName = "code")]
            public int code { get; set; }

            [JsonProperty(PropertyName = "message")]
            public string message { get; set; }
        }
    }
}
