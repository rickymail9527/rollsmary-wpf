using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventReportRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
