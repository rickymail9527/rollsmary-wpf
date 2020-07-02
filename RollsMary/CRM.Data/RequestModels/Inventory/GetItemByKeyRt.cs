using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemByKeyRt : BaseRt {
        [DataMember]
        public string pBarcode { get; set; }

        [DataMember]
        public string pSerialNum { get; set; }
    }
}
