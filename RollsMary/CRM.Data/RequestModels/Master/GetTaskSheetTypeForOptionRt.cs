using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTaskSheetTypeForOptionRt : BaseRt {
        [DataMember]
        public string pLangCd { get; set; }
    }
}
