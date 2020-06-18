using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetExpenseTypeRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

}
