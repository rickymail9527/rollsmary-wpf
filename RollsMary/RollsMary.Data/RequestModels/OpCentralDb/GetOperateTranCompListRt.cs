using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class GetOperateTranCompListRt : BaseRt {
        [DataMember]
        public long pTranRID { get; set; }
    }
}
