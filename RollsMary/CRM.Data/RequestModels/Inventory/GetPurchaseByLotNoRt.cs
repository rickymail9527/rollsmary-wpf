using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseByLotNoRt : BaseListRt {
        [DataMember]
        public string pLotNo { get; set; }
        [DataMember]
        public string pLang { get; set; }

    }
}
