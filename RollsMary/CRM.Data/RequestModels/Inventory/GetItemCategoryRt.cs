using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemCategoryRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
