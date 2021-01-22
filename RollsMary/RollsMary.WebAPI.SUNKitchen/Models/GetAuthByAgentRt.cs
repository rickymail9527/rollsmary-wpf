using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUNKitchen.Models {
    public class GetAuthByAgentRt {
        [JsonProperty("agent")]
        public string pAgentCode { get; set; }
    }

    public class GetAuthByAgentRp : ApiResponseBase {
        [JsonProperty("result")]
        public AgentData wAgentData { get; set; }
    }

    // 戶口
    [Serializable]
    [XmlRoot("Record")]
    public class AgentData {
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [XmlAttribute]
        [JsonProperty("agentCodeDisplay")]
        public string wAgentCode_Display { get; set; }

        [XmlAttribute]
        [JsonProperty("cName")]
        public string wCName { get; set; }

        [XmlAttribute]
        [JsonProperty("nickname")]
        public string wNickName { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wAgentLevel { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevel")]
        public string wAgentLevelName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelBgColor")]
        public string wAgentLevelBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("agentLevelFontColor")]
        public string wAgentLevelFontColor { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wAgentType { get; set; }

        [XmlAttribute]
        [JsonProperty("agentType")]
        public string wAgentTypeName { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeBgColor")]
        public string wAgentTypeBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("agentTypeFontColor")]
        public string wAgentTypeFontColor { get; set; }

        [XmlIgnore]
        [JsonProperty("agentIdentity")]
        public AgentIdentityData[] wAgentIdentityLst { get; set; }

        [XmlIgnore]
        [JsonProperty("auth")]
        public AuthData[] wAuthLst { get; set; }
    }

    // 戶口身份
    [Serializable]
    [XmlRoot("Record")]
    public class AgentIdentityData {
        [XmlAttribute]
        [JsonProperty("dept")]
        public string wDept { get; set; }

        [XmlAttribute]
        [JsonProperty("type")]
        public string wType { get; set; }

        [XmlAttribute]
        [JsonProperty("typeName")]
        public string wTypeName { get; set; }

        [XmlAttribute]
        [JsonProperty("bgColor")]
        public string wBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("fontColor")]
        public string wFontColor { get; set; }
    }

    // 授權人
    [Serializable]
    [XmlRoot("Record")]
    public class AuthData {
        [XmlAttribute]
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [XmlAttribute]
        [JsonProperty("cName")]
        public string wCName { get; set; }

        [XmlAttribute]
        [JsonProperty("nickname")]
        public string wNickName { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wLang { get; set; }

        [XmlAttribute]
        [JsonProperty("lang")]
        public string wLangName { get; set; }

        [XmlAttribute]
        [JsonIgnore]
        public string wAuthIdentity { get; set; }

        [XmlAttribute]
        [JsonProperty("authIdentity")]
        public string wAuthIdentityName { get; set; }

        [XmlAttribute]
        [JsonProperty("authIdentityBgColor")]
        public string wAuthIdentityBgColor { get; set; }

        [XmlAttribute]
        [JsonProperty("authIdentityFontColor")]
        public string wAuthIdentityFontColor { get; set; }

        [XmlAttribute]
        [JsonProperty("dob")]
        public string wBirthDate { get; set; }
    }
}