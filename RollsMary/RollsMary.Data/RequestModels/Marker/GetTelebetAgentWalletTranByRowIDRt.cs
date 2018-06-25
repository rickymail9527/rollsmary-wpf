using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetTelebetAgentWalletTranByRowIDRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }


    }
}
