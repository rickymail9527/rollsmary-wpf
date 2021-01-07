using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetCustWinLossRt : BaseRt {

        [DataMember]
        public CustWinLossModel pData { get; set; }
    }
}