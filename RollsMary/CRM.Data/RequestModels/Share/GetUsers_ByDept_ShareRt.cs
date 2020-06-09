using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetUsers_ByDept_ShareRt : BaseRt {
        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}