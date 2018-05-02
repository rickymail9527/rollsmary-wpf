using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetCompByUser_ShareRt : BaseListRt {

        [DataMember]
        public string pUserId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}