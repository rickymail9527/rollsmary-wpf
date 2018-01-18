using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_GetInvoiceInfoRt : BaseRt {
        [DataMember]
        public string RefNo { get; set; }
    }
}
