using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSTemplateByPrefixRt : BaseRt {
        [DataMember]
        public string pTemplateTypePrefix { get; set; }

    }

}
