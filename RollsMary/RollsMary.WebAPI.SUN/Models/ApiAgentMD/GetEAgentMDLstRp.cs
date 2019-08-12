

using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDLstRp : SUNCRMApiResponseBase
    {
        [JsonProperty("rowID")]
        public long RowID{ get; set; }
        [JsonProperty("refNo")]
        public string wRefNo{ get; set; }
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn{ get; set; }
        [JsonProperty("deptRid")]
        public long wDeptRid{ get; set; }
        [JsonProperty("teamRid")]
        public long wTeamRid{ get; set; }
        [JsonProperty("followBy")]
        public long wFollowBy{ get; set; }
        [JsonProperty("curDateTime")]
        public System.DateTime wCurDateTime{ get; set; }
        [JsonProperty("status")]
        public char wStatus{ get; set; }
        [JsonProperty("updBy")]
        public long wUpdBy{ get; set; }
        [JsonProperty("updDt")]
        public System.DateTime wUpdDt{ get; set; }
        [JsonProperty("authBy")]
        public long wAuthBy{ get; set; }
        [JsonProperty("authDt")]
        public System.DateTime wAuthDt{ get; set; }
        [JsonProperty("cName")]
        public string wCName{ get; set; }
        [JsonProperty("createDate")]
        public System.Nullable<System.DateTime> wCreateDate{ get; set; }
        [JsonProperty("birthDate")]
        public System.Nullable<System.DateTime> wBirthDate{ get; set; }
        [JsonProperty("sex")]
        public System.Nullable<char> wSex{ get; set; }
        [JsonProperty("nationality")]
        public string wNationality{ get; set; }
        [JsonProperty("agentType")]
        public string wAgentType{ get; set; }
        [JsonProperty("marketLevelType")]
        public string wMarketLevelType{ get; set; }
        [JsonProperty("followByCName")]
        public string wFollowByCName{ get; set; }
        [JsonProperty("teamName")]
        public string wTeamName{ get; set; }
        [JsonProperty("editCount")]
        public int wEditCount{ get; set; }
        [JsonProperty("isMDAgent")]
        public string wIsMDAgent{ get; set; }
        [JsonProperty("usrId")]
        public string wUsrId{ get; set; }
        [JsonProperty("title")]
        public string wTitle{ get; set; }
        [JsonProperty("followDt")]
        public System.DateTime wFollowDt{ get; set; }
        [JsonProperty("publicTelCountryCode")]
        public string wpublicTelCountryCode{ get; set; }
        [JsonProperty("publicTel")]
        public string wpublicTel{ get; set; }
        [JsonProperty("nationalityName")]
        public string wNationalityName{ get; set; }
        [JsonProperty("agentCode_Display")]
        public string wAgentCode_Display{ get; set; }
        [JsonProperty("agentCode_Old")]
        public string wAgentCode_Old{ get; set; }
        [JsonProperty("agentLevel")]
        public System.Nullable<int> wAgentLevel{ get; set; }
        [JsonProperty("idNo")]
        public string wIDNo{ get; set; }
    }
}