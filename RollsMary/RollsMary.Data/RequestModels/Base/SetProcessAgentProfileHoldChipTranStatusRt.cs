using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetProcessAgentProfileHoldChipTranStatusRt : BaseRt {

        //[DataMember]
        //public long RowID { get; set; }

        [DataMember]
        public string CapitalTranRefNo { get; set; }

        [DataMember]
        public string UUID { get; set; }

        //[DataMember]
        //public long ConfirmBy { get; set; }

        //[DataMember]
        //public int ConfirmCompNo { get; set; }
    }
}
