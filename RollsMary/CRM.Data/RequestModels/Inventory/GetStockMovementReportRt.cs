using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementReportRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
