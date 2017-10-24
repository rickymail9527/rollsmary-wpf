using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class GetSysTableByItemCodeRt : BaseRt {
        [DataMember]
        public string pItemCode { get; set; }
    }
}
