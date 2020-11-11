using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetStockSalesRefNoForShareRt : BaseRt {
        [DataMember]
        public long pStockSalesRid { get; set; }
    }
}
