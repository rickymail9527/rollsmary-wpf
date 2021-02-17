using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetSysTableByTypeRt : BaseListRt {
        [DataMember]
        public string pType { get; set; }
    }
}
