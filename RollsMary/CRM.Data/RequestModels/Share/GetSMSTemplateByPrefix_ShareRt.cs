using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSTemplateByPrefix_ShareRt : BaseListRt {
        [DataMember]
        public string pTemplateTypePrefix { get; set; }

    }

}
