using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetTaskSheetRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
