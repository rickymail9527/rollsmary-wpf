using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesDtlLstRt : BaseRt {
        [DataMember]
        public long pStockSalesRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
