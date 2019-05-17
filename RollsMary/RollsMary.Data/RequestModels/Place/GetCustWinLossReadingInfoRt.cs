using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustWinLossReadingInfoRt : BaseRt {
        [DataMember]
        public long pCustWinLossTranRID { get; set; }
    }
}
