using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class UpdateCustWinLossRemark_CopyAllRt : BaseRt {

        [DataMember]
        public long pCustWinLossTranRID { get; set; }
        [DataMember]
        public string pRemarkType { get; set; }
    }
}
