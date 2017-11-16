using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetIOURefNoRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; } 
    }
}
