using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetSysTableLstRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pDesc { get; set; }

        [DataMember]
        public string pItemCode { get; set; }

        [DataMember]
        public string pValue { get; set; }

        [DataMember]
        public short pIsEditByUser { get; set; }
    }
}
