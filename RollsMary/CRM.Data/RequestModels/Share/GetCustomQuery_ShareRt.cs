using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetCustomQuery_ShareRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
