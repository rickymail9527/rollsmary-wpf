using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
