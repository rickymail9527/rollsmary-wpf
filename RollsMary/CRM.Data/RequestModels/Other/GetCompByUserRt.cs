using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {

    [DataContract]
    public class GetCompByUserRt : BaseListRt {

        [DataMember]
        public string pUserId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}