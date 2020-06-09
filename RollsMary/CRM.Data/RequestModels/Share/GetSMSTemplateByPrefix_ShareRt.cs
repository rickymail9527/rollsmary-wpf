using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSTemplateByPrefix_ShareRt : BaseRt {
        [DataMember]
        public string pTemplateTypePrefix { get; set; }

    }

}
