using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {

    [DataContract]
    public class GetCompByUserRidRt : BaseListRt {

        [DataMember]
        public long pUserRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}