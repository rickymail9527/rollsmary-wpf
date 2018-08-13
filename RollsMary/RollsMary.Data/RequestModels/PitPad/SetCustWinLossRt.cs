using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class SetCustWinLossRt : BaseRt {

        [DataMember]
        public CustWinLossModel pData { get; set; }
    }
}