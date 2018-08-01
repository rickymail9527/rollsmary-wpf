using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetUserByRowIdRt : BaseRt {

        [DataMember]
        public long pUserRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
