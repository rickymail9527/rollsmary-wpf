using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranInstantBySettleTranNoRt : BaseRt {

        [DataMember]
        public string pSettleTranNo { get; set; }
    }
}