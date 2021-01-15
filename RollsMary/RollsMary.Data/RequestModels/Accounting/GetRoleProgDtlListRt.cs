using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
   public class GetRoleProgDtlListRt : BaseRt{
        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public string pProgCd { get; set; }

        [DataMember]
        public string pType { get; set; } 
    }
}
