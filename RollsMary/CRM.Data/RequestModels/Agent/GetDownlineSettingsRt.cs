using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetDownlineSettingsRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public int pForDownline { get; set; }
        [DataMember]
        public string pUplineSettingType { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
