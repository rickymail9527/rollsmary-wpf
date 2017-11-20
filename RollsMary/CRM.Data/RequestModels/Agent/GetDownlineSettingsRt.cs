using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetDownlineSettingsRt : BaseListRt {

        [DataMember]
        public string pwAgentCodeIn { get; set; }
        [DataMember]
        public int pwForDownline { get; set; }
        [DataMember]
        public string pwUplineSettingType { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}
