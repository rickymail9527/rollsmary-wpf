using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetSMSTemplateByTemplatePrefixRt : BaseListRt {
        [DataMember]
        public string pTemplateTypePrefix { get; set; }

    }

}
