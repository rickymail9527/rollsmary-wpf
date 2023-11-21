using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSpecialIOUTran_ByRefNoTypeRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}