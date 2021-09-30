using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetTelebetAgentWalletTranByRowIDRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }

    }
}