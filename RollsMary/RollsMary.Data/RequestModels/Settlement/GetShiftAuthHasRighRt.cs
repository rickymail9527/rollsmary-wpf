using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetShiftAuthHasRighRt : BaseRt {

        [DataMember]
        public int? wAuthCompNo { get; set; }

        [DataMember]
        public string wDate { get; set; }

        [DataMember]
        public string wShift { get; set; }

        [DataMember]
        public string wCiphers { get; set; }

        [DataMember]
        public string wAuthEntry { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }
    }
}