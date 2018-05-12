using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetSMSLvlTemplateRt : BaseListRt {
        [DataMember]
        public string pSMSTemplateType { get; set; }
        [DataMember]
        public int pRecipientType { get; set; }
        [DataMember]
        public string pLang { get; set; }
    }
}
