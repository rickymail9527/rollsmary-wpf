using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetIOUTran_RemainRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}