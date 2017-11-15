using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTran_ByRowIDRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}