using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class CRM_GetUsrSMSGroupBySMSTypeRt : BaseRt {
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
