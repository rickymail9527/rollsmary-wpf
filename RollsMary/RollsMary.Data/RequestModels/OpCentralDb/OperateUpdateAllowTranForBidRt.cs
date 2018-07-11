using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class OperateUpdateAllowTranForBidRt : BaseRt {
        [DataMember]
        public string pRefNoOutside { get; set; }

        [DataMember]
        public char pIsAllow { get; set; }
    }
}
