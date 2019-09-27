using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class SetTelebetPropsChipTranByRowIdRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pUuidChipB { get; set; }

        [DataMember]
        public string pUuidRolling { get; set; }

        [DataMember]
        public string pIsUuidChipB { get; set; }

        [DataMember]
        public string pIsUuidRolling { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}