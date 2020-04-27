using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAdviceFollowLstRt : BaseRt {
        [DataMember]
        public long pAdviceRID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
