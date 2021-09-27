using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetLookUpByTypeLstRt : BaseRt {
        [DataMember]
        public string pType { get; set; }
    }
}
