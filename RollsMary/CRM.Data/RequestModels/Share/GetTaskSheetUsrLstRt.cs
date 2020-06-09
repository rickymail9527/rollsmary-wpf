using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetTaskSheetUsrLstRt : BaseRt {
        [DataMember]
        public long pTaskSheetRid { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
