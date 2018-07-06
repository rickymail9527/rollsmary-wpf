using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetGiftRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
        [DataMember]
        public string pLangCd { get; set; }
    }
}
