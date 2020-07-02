using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemSerialRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pLang { get; set; }
    }
}
