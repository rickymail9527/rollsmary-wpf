using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetDepositByRefNoRt : BaseListRt {
        [DataMember]
        public string pUserLineGrp { get; set; }
        [DataMember]
        public string pRefNo { get; set; }
        [DataMember]
        public char? pType { get; set; }
    }
}
