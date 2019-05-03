using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetStockSalesRefNoForShareRp : BaseRp {
        [DataMember]
        public List<GetStockSalesRefNoForShareResult> wLst { get; set; }
    }
}