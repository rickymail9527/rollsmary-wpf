using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetAllLookUpByTypeLstRt : BaseListRt {
        [DataMember]
        public string pType { get; set; }
    }
}