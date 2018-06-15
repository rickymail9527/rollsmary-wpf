using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class GetOperateTranCustHisRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
