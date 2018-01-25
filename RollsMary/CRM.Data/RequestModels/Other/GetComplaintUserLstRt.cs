using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetComplaintUserLstRt : BaseListRt {
        [DataMember]
        public string pLangCd { get; set; }
    }
}
