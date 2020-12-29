using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentReportRt : BaseRt {
        [DataMember]
        public string pXMLFilter { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
