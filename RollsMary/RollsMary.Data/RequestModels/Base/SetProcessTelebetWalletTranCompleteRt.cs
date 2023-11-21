using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetProcessTelebetWalletTranCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetWalletTranRID { get; set; }

        [DataMember]
        public string pUUIDChipB { get; set; }

        [DataMember]
        public string pUUIDMarker { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
