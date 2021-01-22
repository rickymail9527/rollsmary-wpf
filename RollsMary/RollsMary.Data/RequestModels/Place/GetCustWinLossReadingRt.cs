using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustWinLossReadingRt : BaseRt {
        [DataMember]
        public long pCustWinLossTranRID { get; set; }
    }
}
